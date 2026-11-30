<?php
require __DIR__ . '/../../src/init.php';

api_start(false, 'GET');
require_admin();

json_response(200, ['success' => true, 'min_shared_movies' => get_min_shared_movies()]);

?>