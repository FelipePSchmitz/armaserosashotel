<?php

declare(strict_types=1);

use App\Database\Conexao;

$autoloadPath = __DIR__ . '/vendor/autoload.php';
if (is_file($autoloadPath)) {
    require_once $autoloadPath;
} else {
    spl_autoload_register(static function (string $classe): void {
        $prefixo = 'App\\';
        if (!str_starts_with($classe, $prefixo)) {
            return;
        }

        $caminhoRelativo = str_replace('\\', '/', substr($classe, strlen($prefixo)));
        $arquivo = __DIR__ . '/src/' . $caminhoRelativo . '.php';
        if (is_file($arquivo)) {
            require_once $arquivo;
        }
    });
}

Conexao::carregarEnv(__DIR__ . '/.env');

try {
    $pdo = Conexao::criar();
} catch (PDOException) {
    if (PHP_SAPI !== 'cli') {
        http_response_code(500);
    }

    exit('Serviço temporariamente indisponível. Verifique as configurações de conexão do ambiente.');
}
