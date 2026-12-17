<?php

spl_autoload_register(function (string $className): void {
    $path = str_replace('\\', '/', $className);

    $file = __DIR__ . '/' . $path . '.php';

    if (file_exists($file)) {
        require_once $file;
    }
});