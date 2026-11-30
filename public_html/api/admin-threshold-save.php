<?php
require __DIR__ . '/../../src/init.php';

$data = api_start();
require_admin();

$value = $data['min_shared_movies'] ?? null;

//only whole numbers from 1 to 50 (a text, a decimal or 0 are rejected)
if (!is_int($value) || $value < 1 || $value > 50) {
    json_response(400, ['success' => false, 'error' => 'Enter a whole number between 1 and 50.']);
}

$stmt = db()->prepare(
    "INSERT INTO settings (name, value) VALUES ('min_shared_movies', ?)
     ON DUPLICATE KEY UPDATE value = VALUES(value)"
);
$stmt->execute([(string) $value]);

//a lower number can create new matches right away
try {
    update_matches();
} catch (Throwable $e) {
    error_log('MovieMatch matching error: ' . $e->getMessage());
}

json_response(200, ['success' => true, 'min_shared_movies' => $value]);

?>