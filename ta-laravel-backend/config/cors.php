<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Cross-Origin Resource Sharing (CORS) Configuration
    |--------------------------------------------------------------------------
    */

    // Pastikan rute API dan rute cookie Sanctum diizinkan
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => ['*'],

    // Untuk development, Anda bisa gunakan ['*']. 
    // Namun jika menggunakan Sanctum (supports_credentials = true), 
    // biasanya '*' tidak diizinkan oleh browser. Anda harus mendefinisikan port Flutter-nya.
    'allowed_origins' => ['http://localhost:8080', 'http://127.0.0.1:8080'], 

    'allowed_origins_patterns' => [],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => true, 
];