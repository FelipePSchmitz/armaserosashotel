<?php

declare(strict_types=1);

namespace App\Support;

class Formatador
{
    /** @var array<string, string> */
    private const MAPA_ACENTOS = [
        'á' => 'a', 'à' => 'a', 'â' => 'a', 'ã' => 'a', 'ä' => 'a',
        'Á' => 'a', 'À' => 'a', 'Â' => 'a', 'Ã' => 'a', 'Ä' => 'a',
        'é' => 'e', 'è' => 'e', 'ê' => 'e', 'ë' => 'e',
        'É' => 'e', 'È' => 'e', 'Ê' => 'e', 'Ë' => 'e',
        'í' => 'i', 'ì' => 'i', 'î' => 'i', 'ï' => 'i',
        'Í' => 'i', 'Ì' => 'i', 'Î' => 'i', 'Ï' => 'i',
        'ó' => 'o', 'ò' => 'o', 'ô' => 'o', 'õ' => 'o', 'ö' => 'o',
        'Ó' => 'o', 'Ò' => 'o', 'Ô' => 'o', 'Õ' => 'o', 'Ö' => 'o',
        'ú' => 'u', 'ù' => 'u', 'û' => 'u', 'ü' => 'u',
        'Ú' => 'u', 'Ù' => 'u', 'Û' => 'u', 'Ü' => 'u',
        'ç' => 'c', 'Ç' => 'c',
        'ñ' => 'n', 'Ñ' => 'n',
    ];

    public static function moeda(float|int|string $valor): string
    {
        return number_format((float) $valor, 2, ',', '.');
    }

    public static function classeStatus(string $status): string
    {
        $semAcentos = strtr(trim($status), self::MAPA_ACENTOS);
        $minusculo = strtolower(str_replace(['_', ' '], '-', $semAcentos));
        $normalizado = preg_replace('/[^a-z0-9-]/', '', $minusculo) ?? '';
        $limpo = trim($normalizado, '-');

        return 'status-' . ($limpo !== '' ? $limpo : 'indefinido');
    }

    public static function escapar(string|int|float|null $valor): string
    {
        return htmlspecialchars((string) ($valor ?? ''), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    }

    /**
     * @param array<string, mixed> $quarto
     */
    public static function descricaoOpcaoQuarto(array $quarto): string
    {
        $numero = (string) ($quarto['numero'] ?? '');
        $tipo = (string) ($quarto['tipo_quarto'] ?? '');
        $capacidade = (int) ($quarto['capacidade'] ?? 0);
        $status = strtolower(trim((string) ($quarto['status'] ?? 'disponivel')));

        $descricaoBase = sprintf('Quarto %s - %s (Até %d hóspedes)', $numero, $tipo, $capacidade);
        if ($status === 'disponivel') {
            return $descricaoBase;
        }

        $rotuloIndisponivel = $status === 'manutencao' ? 'Em manutenção' : 'Indisponível';

        return sprintf('%s — [%s]', $descricaoBase, $rotuloIndisponivel);
    }
}
