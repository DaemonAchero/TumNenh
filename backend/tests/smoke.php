<?php

declare(strict_types=1);

/**
 * End-to-end smoke test against a running server.
 *
 *   php artisan serve --port=8123
 *   php backend/tests/smoke.php http://127.0.0.1:8123
 *
 * Walks every role once: catalog -> customer order -> owner accept ->
 * driver deliver -> owner analytics. Exits non-zero on the first failure.
 * Writable state is reset first so the run is repeatable; pass --keep to
 * leave storage/app/local untouched.
 */

$base = rtrim($argv[1] ?? 'http://127.0.0.1:8123', '/').'/api/v1';
$failures = 0;
$checks = 0;

if (! in_array('--keep', $argv, true)) {
    foreach (glob(dirname(__DIR__).'/storage/app/local/*.json') ?: [] as $file) {
        @unlink($file);
    }
}

$probe = curl_init(str_replace('/v1', '', $base));
curl_setopt_array($probe, [CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => 10]);

if (curl_exec($probe) === false) {
    fwrite(STDERR, "No server at {$base}.\nStart one with: php artisan serve --port=8123\n");
    exit(2);
}

curl_close($probe);

/**
 * @return array{status: int, body: mixed}
 */
function call(string $method, string $url, ?array $payload = null, ?string $token = null): array
{
    $ch = curl_init($url);
    $headers = ['Accept: application/json', 'Content-Type: application/json; charset=utf-8'];

    if ($token !== null) {
        $headers[] = "Authorization: Bearer {$token}";
    }

    curl_setopt_array($ch, [
        CURLOPT_CUSTOMREQUEST => $method,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_TIMEOUT => 15,
    ]);

    if ($payload !== null) {
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload, JSON_UNESCAPED_UNICODE));
    }

    $raw = (string) curl_exec($ch);
    $status = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    return ['status' => $status, 'body' => json_decode($raw, true), 'raw' => $raw];
}

function check(string $label, bool $ok, string $detail = ''): void
{
    global $failures, $checks;

    $checks++;

    if (! $ok) {
        $failures++;
    }

    printf("%s  %s%s\n", $ok ? 'PASS' : 'FAIL', $label, $detail !== '' ? "  ({$detail})" : '');
}

function data(array $response, string $path = '')
{
    $value = $response['body'];

    foreach (array_filter(explode('.', $path)) as $key) {
        if (! is_array($value) || ! array_key_exists($key, $value)) {
            return null;
        }

        $value = $value[$key];
    }

    return $value;
}

echo "== public ==\n";

$root = call('GET', str_replace('/v1', '', $base));
check('GET /api', $root['status'] === 200 && data($root, 'ok') === true);

$stores = call('GET', $base.'/catalog/stores?per_page=3');
check('catalog list', $stores['status'] === 200 && count(data($stores, 'data')) === 3);
check('catalog pagination meta', (int) data($stores, 'meta.total') === 972, 'total='.data($stores, 'meta.total'));

$first = data($stores, 'data')[0] ?? [];
check('khmer survives transport', is_string($first['name_km'] ?? null) && $first['name_km'] !== '', $first['name_km'] ?? '(none)');

$search = call('GET', $base.'/catalog/stores?q=soup&sort=rating');
check('catalog search', $search['status'] === 200 && (int) data($search, 'meta.total') > 0, 'hits='.data($search, 'meta.total'));

$storeNo = 'MS1772901734677389312';
$menu = call('GET', $base.'/catalog/stores/'.$storeNo.'/menu');
check('store menu', $menu['status'] === 200 && count(data($menu, 'data')) === 5);

echo "\n== customer ==\n";

$login = call('POST', $base.'/auth/login', ['phone' => '+855100000001', 'password' => 'password']);
$customer = (string) data($login, 'data.token');
check('customer login', $login['status'] === 200 && $customer !== '');
check('bad password rejected', call('POST', $base.'/auth/login', ['phone' => '+855100000001', 'password' => 'nope'])['status'] === 401);

$quote = call('POST', $base.'/customer/cart/quote', [
    'store_no' => $storeNo,
    'items' => [['product_id' => '2432090', 'quantity' => 2]],
], $customer);
check('quote recalculated server-side', abs((float) data($quote, 'data.subtotal') - 12.0) < 0.001, 'subtotal='.data($quote, 'data.subtotal'));
check('quote adds delivery fee', abs((float) data($quote, 'data.total') - 12.75) < 0.001, 'total='.data($quote, 'data.total'));

$tampered = call('POST', $base.'/customer/cart/quote', [
    'store_no' => $storeNo,
    'items' => [['product_id' => '2432090', 'quantity' => 1, 'unit_price' => 0.01]],
], $customer);
check('client price ignored', abs((float) data($tampered, 'data.subtotal') - 6.0) < 0.001, 'subtotal='.data($tampered, 'data.subtotal'));

$order = call('POST', $base.'/customer/orders', [
    'store_no' => $storeNo,
    'items' => [['product_id' => '2432090', 'quantity' => 1]],
    'address' => 'St. 288, Toul Kork, Phnom Penh',
    'note' => 'Smoke test',
], $customer);
$orderId = (string) data($order, 'data.id');
check('order created', $order['status'] === 201 && data($order, 'data.status') === 'pending', $orderId);
check('order total includes fee', abs((float) data($order, 'data.total') - 6.75) < 0.001);

check('order history lists it', count(call('GET', $base.'/customer/orders', null, $customer)['body']['data'] ?? []) > 0);
check('order detail', data(call('GET', $base.'/customer/orders/'.$orderId, null, $customer), 'data.id') === $orderId);

$address = call('POST', $base.'/customer/addresses', ['label' => 'Home', 'line' => 'St. 288', 'is_default' => true], $customer);
$addressId = (string) data($address, 'data.id');
check('address created', $address['status'] === 201 && $addressId !== '');
check('address updated', data(call('PATCH', $base.'/customer/addresses/'.$addressId, ['label' => 'Work'], $customer), 'data.label') === 'Work');
check('address deleted', data(call('DELETE', $base.'/customer/addresses/'.$addressId, null, $customer), 'data.deleted') === true);

echo "\n== owner ==\n";

$ownerLogin = call('POST', $base.'/auth/login', ['phone' => '+855100000002', 'password' => 'password']);
$owner = (string) data($ownerLogin, 'data.token');
check('owner login', $ownerLogin['status'] === 200 && data($ownerLogin, 'data.user.store_no') === $storeNo);

check('owner store resolves from token', data(call('GET', $base.'/owner/store', null, $owner), 'data.store_no') === $storeNo);
check('owner menu', count(call('GET', $base.'/owner/menu', null, $owner)['body']['data'] ?? []) === 5);

$accept = call('PATCH', $base.'/owner/orders/'.$orderId.'/status', ['status' => 'accepted'], $owner);
check('owner accepts order', data($accept, 'data.status') === 'accepted');

$skip = call('PATCH', $base.'/owner/orders/'.$orderId.'/status', ['status' => 'delivered'], $owner);
check('illegal transition rejected', $skip['status'] === 422 && data($skip, 'error.code') === 'invalid_transition');

$prep = call('PATCH', $base.'/owner/orders/'.$orderId.'/status', ['status' => 'preparing'], $owner);
$ready = call('PATCH', $base.'/owner/orders/'.$orderId.'/status', ['status' => 'ready'], $owner);
check('owner prepares and readies', data($prep, 'data.status') === 'preparing' && data($ready, 'data.status') === 'ready');

$off = call('PATCH', $base.'/owner/store/status', ['is_open' => false], $owner);
check('store closes', data($off, 'data.is_open') === false);
call('PATCH', $base.'/owner/store/status', ['is_open' => true], $owner);

check('menu availability toggle', data(call('PATCH', $base.'/owner/menu/2432090/availability', ['is_available' => false], $owner), 'data.is_available') === false);
call('PATCH', $base.'/owner/menu/2432090/availability', ['is_available' => true], $owner);

$summary = call('GET', $base.'/owner/analytics/summary', null, $owner);
check('analytics summary', $summary['status'] === 200 && (int) data($summary, 'data.orders') >= 5, 'orders='.data($summary, 'data.orders'));

echo "\n== driver ==\n";

$driverLogin = call('POST', $base.'/auth/login', ['phone' => '+855100000003', 'password' => 'password']);
$driver = (string) data($driverLogin, 'data.token');
check('driver login', $driverLogin['status'] === 200);

check('driver online toggle', data(call('PATCH', $base.'/driver/status', ['online' => true], $driver), 'data.is_online') === true);

$jobs = call('GET', $base.'/driver/jobs', null, $driver);
$available = null;

foreach (data($jobs, 'data') ?? [] as $job) {
    if (($job['status'] ?? '') === 'available') {
        $available = $job;
        break;
    }
}

check('available job exists', $available !== null, $available['id'] ?? 'none');

if ($available !== null) {
    $jobId = (string) $available['id'];
    $claim = call('POST', $base.'/driver/jobs/'.$jobId.'/accept', null, $driver);
    check('job accepted', data($claim, 'data.status') === 'assigned' && data($claim, 'data.driver_id') !== null);

    check('double accept blocked', call('POST', $base.'/driver/jobs/'.$jobId.'/accept', null, $driver)['status'] === 409);

    $pickup = call('POST', $base.'/driver/jobs/'.$jobId.'/advance', null, $driver);
    $delivering = call('POST', $base.'/driver/jobs/'.$jobId.'/advance', null, $driver);
    $delivered = call('POST', $base.'/driver/jobs/'.$jobId.'/advance', null, $driver);
    check('job walks to delivered', data($pickup, 'data.status') === 'picked_up'
        && data($delivering, 'data.status') === 'delivering'
        && data($delivered, 'data.status') === 'delivered');

    check('closed job blocks advance', call('POST', $base.'/driver/jobs/'.$jobId.'/advance', null, $driver)['status'] === 422);

    $linkedOrder = (string) ($available['order_id'] ?? '');
    $orderRow = call('GET', $base.'/owner/orders/'.$linkedOrder, null, $owner);
    check('order status synced from job', data($orderRow, 'data.status') === 'delivered', 'order='.data($orderRow, 'data.status'));
}

$earnings = call('GET', $base.'/driver/earnings', null, $driver);
check('earnings totals', $earnings['status'] === 200 && (int) data($earnings, 'data.completed') >= 1, 'total='.data($earnings, 'data.total'));

echo "\n== access control ==\n";

check('missing token', call('GET', $base.'/customer/orders')['status'] === 401);
check('garbage token', call('GET', $base.'/customer/orders', null, 'deadbeef')['status'] === 401);
check('customer blocked from owner routes', call('GET', $base.'/owner/store', null, $customer)['status'] === 403);
check('driver blocked from customer routes', call('GET', $base.'/customer/orders', null, $driver)['status'] === 403);
check('owner blocked from driver routes', call('GET', $base.'/driver/jobs', null, $owner)['status'] === 403);
check('validation returns json', call('POST', $base.'/auth/login', ['phone' => ''])['status'] === 422);

$me = call('GET', $base.'/auth/me', null, $customer);
check('auth/me', data($me, 'data.role') === 'customer');

$logout = call('POST', $base.'/auth/logout', null, $customer);
check('logout', data($logout, 'data.logged_out') === true);
check('token revoked', call('GET', $base.'/auth/me', null, $customer)['status'] === 401);

echo "\n".($failures === 0
    ? "ALL PASS — {$checks} checks\n"
    : "{$failures} of {$checks} checks FAILED\n");

exit($failures === 0 ? 0 : 1);
