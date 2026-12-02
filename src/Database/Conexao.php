<?php

declare(strict_types=1);

namespace App\Database;

use PDO;
use PDOException;

class Conexao
{
    public static function carregarEnv(?string $caminhoArquivo = null): void
    {
        $caminho = $caminhoArquivo ?? dirname(__DIR__, 2) . '/.env';
        if (!is_file($caminho) || !is_readable($caminho)) {
            return;
        }

        $linhas = file($caminho, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        foreach ($linhas ?: [] as $linha) {
            self::processarLinhaEnv($linha);
        }
    }

    /**
     * @param array<string, string>|null $ambiente
     * @return array{host: string, port: string, dbname: string, user: string, credencial: string}
     */
    public static function obterConfiguracao(?array $ambiente = null): array
    {
        return [
            'host' => self::lerVariavel('DB_HOST', 'localhost', $ambiente),
            'port' => self::lerVariavel('DB_PORT', '5432', $ambiente),
            'dbname' => self::lerVariavel('DB_NAME', 'sistema_hoteis', $ambiente),
            'user' => self::lerVariavel('DB_USER', 'postgres', $ambiente),
            'credencial' => self::lerVariavel('DB_PASS', '', $ambiente),
        ];
    }

    /**
     * @param array{host: string, port: string, dbname: string} $configuracao
     */
    public static function montarDsn(array $configuracao): string
    {
        return sprintf(
            'pgsql:host=%s;port=%s;dbname=%s',
            $configuracao['host'],
            $configuracao['port'],
            $configuracao['dbname']
        );
    }

    /**
     * @return array<int, mixed>
     */
    public static function opcoesPadrao(): array
    {
        return [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ];
    }

    /**
     * @param array<string, string>|null $ambiente
     */
    public static function criar(?array $ambiente = null): PDO
    {
        $configuracao = self::obterConfiguracao($ambiente);
        $dsn = self::montarDsn($configuracao);

        try {
            return new PDO(
                $dsn,
                $configuracao['user'],
                $configuracao['credencial'],
                self::opcoesPadrao()
            );
        } catch (PDOException $excecao) {
            throw new PDOException('Não foi possível estabelecer conexão com o banco de dados.', 0, $excecao);
        }
    }

    private static function processarLinhaEnv(string $linha): void
    {
        $limpa = trim($linha);
        if (self::ehLinhaIgnoravel($limpa)) {
            return;
        }

        [$chaveBruta, $valorBruto] = explode('=', $limpa, 2);
        $chave = trim($chaveBruta);
        if ($chave === '' || self::variavelJaDefinida($chave)) {
            return;
        }

        $valor = self::removerAspasExternas(trim($valorBruto));
        $_ENV[$chave] = $valor;
        putenv(sprintf('%s=%s', $chave, $valor));
    }

    private static function ehLinhaIgnoravel(string $linha): bool
    {
        return $linha === '' || str_starts_with($linha, '#') || !str_contains($linha, '=');
    }

    private static function variavelJaDefinida(string $chave): bool
    {
        return array_key_exists($chave, $_ENV) || getenv($chave) !== false;
    }

    private static function removerAspasExternas(string $valor): string
    {
        $tamanho = strlen($valor);
        if ($tamanho < 2) {
            return $valor;
        }

        $par = $valor[0] . $valor[$tamanho - 1];
        if ($par === '""' || $par === "''") {
            return substr($valor, 1, -1);
        }

        return $valor;
    }

    /**
     * @param array<string, string>|null $ambiente
     */
    private static function lerVariavel(string $chave, string $padrao, ?array $ambiente): string
    {
        if ($ambiente !== null) {
            return $ambiente[$chave] ?? $padrao;
        }

        if (isset($_ENV[$chave]) && is_string($_ENV[$chave])) {
            return $_ENV[$chave];
        }

        $valorEnv = getenv($chave);

        return $valorEnv !== false ? $valorEnv : $padrao;
    }
}
