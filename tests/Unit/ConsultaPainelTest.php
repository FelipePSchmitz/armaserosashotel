<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Database\Conexao;
use App\Repository\PainelRepository;
use App\Support\Formatador;
use PDO;
use PDOException;
use PDOStatement;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class ConsultaPainelTest extends TestCase
{
    public function testObterTotaisDashboardRetornaContadoresAgregados(): void
    {
        $stmt = $this->createStub(PDOStatement::class);
        $stmt->method('fetch')->willReturn([
            'total_hoteis' => '3',
            'total_quartos' => '24',
            'total_hospedes' => '15',
            'total_reservas' => '22',
        ]);

        $pdo = $this->createMock(PDO::class);
        $pdo->expects(self::once())
            ->method('query')
            ->with(self::stringContains('total_hoteis'))
            ->willReturn($stmt);

        $repositorio = new PainelRepository($pdo);

        self::assertSame(
            [
                'hoteis' => 3,
                'quartos' => 24,
                'hospedes' => 15,
                'reservas' => 22,
            ],
            $repositorio->obterTotaisDashboard()
        );
    }

    public function testListagensOperacionaisEFallbackQuandoConsultaVazia(): void
    {
        $hoteisEsperados = [['id_hotel' => 1, 'nome' => 'Hotel Sol Dourado']];
        $quartosEsperados = [['id_quarto' => 1, 'numero' => '101', 'status' => 'disponivel']];
        $hospedesEsperados = [['id_hospede' => 1, 'nome' => 'Ana Silva']];
        $reservasEsperadas = [['id_reserva' => 1, 'hospede' => 'Ana Silva', 'status' => 'confirmada']];

        $stmtHoteis = $this->createStub(PDOStatement::class);
        $stmtHoteis->method('fetchAll')->willReturn($hoteisEsperados);

        $stmtQuartos = $this->createStub(PDOStatement::class);
        $stmtQuartos->method('fetchAll')->willReturn($quartosEsperados);

        $stmtHospedes = $this->createStub(PDOStatement::class);
        $stmtHospedes->method('fetchAll')->willReturn($hospedesEsperados);

        $stmtReservas = $this->createStub(PDOStatement::class);
        $stmtReservas->method('fetchAll')->willReturn($reservasEsperadas);

        $pdo = $this->createStub(PDO::class);
        $pdo->method('query')->willReturnOnConsecutiveCalls(
            $stmtHoteis,
            $stmtQuartos,
            $stmtHospedes,
            $stmtReservas,
            false,
            false,
            false,
            false,
            false
        );

        $repositorio = new PainelRepository($pdo);

        self::assertSame($hoteisEsperados, $repositorio->listarHoteis());
        self::assertSame($quartosEsperados, $repositorio->listarQuartos());
        self::assertSame($hospedesEsperados, $repositorio->listarHospedes());
        self::assertSame($reservasEsperadas, $repositorio->listarReservas());

        self::assertSame(
            ['hoteis' => 0, 'quartos' => 0, 'hospedes' => 0, 'reservas' => 0],
            $repositorio->obterTotaisDashboard()
        );
        self::assertSame([], $repositorio->listarHoteis());
        self::assertSame([], $repositorio->listarQuartos());
        self::assertSame([], $repositorio->listarHospedes());
        self::assertSame([], $repositorio->listarReservas());
    }

    /**
     * @return array<string, array{0: float|int|string, 1: string}>
     */
    public static function provedorValoresMonetariosBrl(): array
    {
        return [
            'valor inteiro' => [180, '180,00'],
            'milhar com centavos' => [1234.56, '1.234,56'],
            'string numerica do banco' => ['1350.00', '1.350,00'],
            'zero' => [0.0, '0,00'],
            'dezena de milhar' => [12500.5, '12.500,50'],
        ];
    }

    #[DataProvider('provedorValoresMonetariosBrl')]
    public function testFormataValoresMonetariosEmBrl(float|int|string $valor, string $esperado): void
    {
        self::assertSame($esperado, Formatador::moeda($valor));
    }

    /**
     * @return array<string, array{0: string, 1: string}>
     */
    public static function provedorStatusCss(): array
    {
        return [
            'pendente padrao' => ['pendente', 'status-pendente'],
            'confirmada com maiusculas' => ['Confirmada', 'status-confirmada'],
            'concluida sem acento' => ['concluida', 'status-concluida'],
            'concluida com acento minusculo' => ['concluída', 'status-concluida'],
            'concluida com acento maiusculo' => ['CONCLUÍDA', 'status-concluida'],
            'cancelada com espacos' => ['  cancelada  ', 'status-cancelada'],
            'nao compareceu com underscore e til' => ['não_compareceu', 'status-nao-compareceu'],
            'vazio ou simbolos invalidos' => ['***', 'status-indefinido'],
        ];
    }

    #[DataProvider('provedorStatusCss')]
    public function testNormalizaClasseCssDeStatusComSeguranca(string $status, string $esperado): void
    {
        self::assertSame($esperado, Formatador::classeStatus($status));
    }

    /**
     * @return array<string, array{0: string|null, 1: string}>
     */
    public static function provedorPayloadsXss(): array
    {
        return [
            'tag script classica' => [
                '<script>alert("xss")</script>',
                '&lt;script&gt;alert(&quot;xss&quot;)&lt;/script&gt;',
            ],
            'aspas simples em atributo' => [
                "' onclick='alert(1)'",
                '&#039; onclick=&#039;alert(1)&#039;',
            ],
            'imagem com evento onerror' => [
                '<img src=x onerror="alert(1)">',
                '&lt;img src=x onerror=&quot;alert(1)&quot;&gt;',
            ],
            'valor nulo' => [null, ''],
        ];
    }

    #[DataProvider('provedorPayloadsXss')]
    public function testNeutralizaPayloadsXss(string|null $entrada, string $esperado): void
    {
        self::assertSame($esperado, Formatador::escapar($entrada));
    }

    public function testGeraDescricaoDeOpcaoDeQuartoComIndicadorDeDisponibilidade(): void
    {
        self::assertSame(
            'Quarto 101 - Standard (Até 2 hóspedes)',
            Formatador::descricaoOpcaoQuarto([
                'numero' => '101',
                'tipo_quarto' => 'Standard',
                'capacidade' => 2,
                'status' => 'disponivel',
            ])
        );

        self::assertSame(
            'Quarto 105 - Standard (Até 2 hóspedes) — [Em manutenção]',
            Formatador::descricaoOpcaoQuarto([
                'numero' => '105',
                'tipo_quarto' => 'Standard',
                'capacidade' => 2,
                'status' => 'manutencao',
            ])
        );

        self::assertSame(
            'Quarto 106 - Luxo (Até 3 hóspedes) — [Indisponível]',
            Formatador::descricaoOpcaoQuarto([
                'numero' => '106',
                'tipo_quarto' => 'Luxo',
                'capacidade' => 3,
                'status' => 'inativo',
            ])
        );
    }

    public function testConexaoCarregaEnvEMantemOpcoesPdoSegurasSemVazarDetalhes(): void
    {
        $arquivoTemp = tempnam(sys_get_temp_dir(), 'env_hotel_');
        self::assertNotFalse($arquivoTemp);

        file_put_contents(
            $arquivoTemp,
            "# Comentario ignorado\n"
            . "LINHA_SEM_IGUAL\n"
            . "=valor_sem_chave\n"
            . "APP_PRE_EXISTENTE=valor_do_arquivo\n"
            . "APP_TEST_HOST=\"db.hotel.local\"\n"
            . "APP_TEST_PORT='5433'\n"
            . "APP_TEST_CURTO=1\n"
        );

        $_ENV['APP_PRE_EXISTENTE'] = 'valor_preservado';

        try {
            Conexao::carregarEnv($arquivoTemp . '_inexistente');
            Conexao::carregarEnv($arquivoTemp);

            self::assertSame('valor_preservado', $_ENV['APP_PRE_EXISTENTE']);
            self::assertSame('db.hotel.local', $_ENV['APP_TEST_HOST'] ?? null);
            self::assertSame('5433', getenv('APP_TEST_PORT'));
            self::assertSame('1', $_ENV['APP_TEST_CURTO'] ?? null);
        } finally {
            @unlink($arquivoTemp);
            unset(
                $_ENV['APP_PRE_EXISTENTE'],
                $_ENV['APP_TEST_HOST'],
                $_ENV['APP_TEST_PORT'],
                $_ENV['APP_TEST_CURTO']
            );
            putenv('APP_TEST_HOST');
            putenv('APP_TEST_PORT');
            putenv('APP_TEST_CURTO');
        }

        $config = Conexao::obterConfiguracao([
            'DB_HOST' => '127.0.0.1',
            'DB_PORT' => '1',
            'DB_NAME' => 'banco_inexistente',
            'DB_USER' => 'postgres',
        ]);

        self::assertSame('pgsql:host=127.0.0.1;port=1;dbname=banco_inexistente', Conexao::montarDsn($config));
        self::assertSame('', $config['credencial']);

        $opcoes = Conexao::opcoesPadrao();
        self::assertSame(PDO::ERRMODE_EXCEPTION, $opcoes[PDO::ATTR_ERRMODE]);
        self::assertSame(PDO::FETCH_ASSOC, $opcoes[PDO::ATTR_DEFAULT_FETCH_MODE]);
        self::assertFalse($opcoes[PDO::ATTR_EMULATE_PREPARES]);

        $_ENV['DB_HOST'] = 'env-superglobal.local';
        try {
            $viaSuperglobal = Conexao::obterConfiguracao();
            self::assertSame('env-superglobal.local', $viaSuperglobal['host']);
        } finally {
            unset($_ENV['DB_HOST']);
        }

        $padrao = Conexao::obterConfiguracao();
        self::assertNotEmpty($padrao['host']);

        $this->expectException(PDOException::class);
        $this->expectExceptionMessage('Não foi possível estabelecer conexão com o banco de dados.');

        Conexao::criar($config);
    }
}
