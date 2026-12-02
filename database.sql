--
-- Script de instalacao do banco Sistema Hoteis
-- Execute este arquivo no Query Tool do pgAdmin conectado ao banco sistema_hoteis.
-- Cria estrutura, dados ficticios, sequencias, indices e constraints.
-- PostgreSQL 18 (dump original); SQL utiliza recursos comuns do PostgreSQL.
-- PostgreSQL database dump
--


-- Dumped from database version 18.0
-- Dumped by pg_dump version 18.0

-- Started on 2026-11-27 20:03:24 -03

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 3899 (class 1262 OID 25398)
-- Name: sistema_hoteis; Type: DATABASE; Schema: -; Owner: postgres
--

-- CREATE DATABASE sistema_hoteis WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'C';


-- ALTER DATABASE sistema_hoteis OWNER TO postgres;


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 240 (class 1259 OID 25625)
-- Name: historico_reserva; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.historico_reserva (
    id_historico integer NOT NULL,
    id_reserva integer NOT NULL,
    id_usuario integer,
    status_anterior character varying(20),
    status_novo character varying(20) NOT NULL,
    alterado_em timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    observacao text
);



--
-- TOC entry 239 (class 1259 OID 25624)
-- Name: historico_reserva_id_historico_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.historico_reserva ALTER COLUMN id_historico ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.historico_reserva_id_historico_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 234 (class 1259 OID 25549)
-- Name: hospedagem; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospedagem (
    id_hospedagem integer NOT NULL,
    id_reserva_quarto integer NOT NULL,
    id_usuario_checkin integer,
    id_usuario_checkout integer,
    checkin_real timestamp with time zone,
    checkout_real timestamp with time zone,
    observacoes text,
    CONSTRAINT ck_hospedagem_datas CHECK (((checkout_real IS NULL) OR ((checkin_real IS NOT NULL) AND (checkout_real >= checkin_real))))
);



--
-- TOC entry 233 (class 1259 OID 25548)
-- Name: hospedagem_id_hospedagem_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.hospedagem ALTER COLUMN id_hospedagem ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hospedagem_id_hospedagem_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 25462)
-- Name: hospede; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospede (
    id_hospede integer NOT NULL,
    nome character varying(150) NOT NULL,
    cpf character varying(14),
    email character varying(150),
    telefone character varying(20),
    data_nascimento date,
    criado_em timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);



--
-- TOC entry 225 (class 1259 OID 25461)
-- Name: hospede_id_hospede_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.hospede ALTER COLUMN id_hospede ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hospede_id_hospede_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 25400)
-- Name: hotel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hotel (
    id_hotel integer NOT NULL,
    nome character varying(150) NOT NULL,
    cnpj character varying(18),
    telefone character varying(20),
    email character varying(150),
    endereco character varying(200) NOT NULL,
    cidade character varying(100) NOT NULL,
    estado character(2) NOT NULL,
    cep character varying(10) NOT NULL,
    ativo boolean DEFAULT true NOT NULL
);



--
-- TOC entry 219 (class 1259 OID 25399)
-- Name: hotel_id_hotel_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.hotel ALTER COLUMN id_hotel ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hotel_id_hotel_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 238 (class 1259 OID 25599)
-- Name: manutencao; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.manutencao (
    id_manutencao integer NOT NULL,
    id_quarto integer NOT NULL,
    id_usuario integer,
    data_inicio timestamp with time zone NOT NULL,
    data_fim timestamp with time zone,
    motivo text NOT NULL,
    status character varying(20) DEFAULT 'aberta'::character varying NOT NULL,
    CONSTRAINT ck_manutencao_datas CHECK (((data_fim IS NULL) OR (data_fim > data_inicio))),
    CONSTRAINT manutencao_status_check CHECK (((status)::text = ANY ((ARRAY['aberta'::character varying, 'em_andamento'::character varying, 'concluida'::character varying, 'cancelada'::character varying])::text[])))
);



--
-- TOC entry 237 (class 1259 OID 25598)
-- Name: manutencao_id_manutencao_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.manutencao ALTER COLUMN id_manutencao ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.manutencao_id_manutencao_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 236 (class 1259 OID 25577)
-- Name: pagamento; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pagamento (
    id_pagamento integer NOT NULL,
    id_reserva integer NOT NULL,
    valor numeric(12,2) NOT NULL,
    metodo character varying(20) NOT NULL,
    status character varying(20) DEFAULT 'pendente'::character varying NOT NULL,
    codigo_transacao character varying(150),
    pago_em timestamp with time zone,
    criado_em timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT pagamento_metodo_check CHECK (((metodo)::text = ANY ((ARRAY['pix'::character varying, 'credito'::character varying, 'debito'::character varying, 'dinheiro'::character varying, 'transferencia'::character varying])::text[]))),
    CONSTRAINT pagamento_status_check CHECK (((status)::text = ANY ((ARRAY['pendente'::character varying, 'aprovado'::character varying, 'recusado'::character varying, 'estornado'::character varying])::text[]))),
    CONSTRAINT pagamento_valor_check CHECK ((valor > (0)::numeric))
);



--
-- TOC entry 235 (class 1259 OID 25576)
-- Name: pagamento_id_pagamento_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.pagamento ALTER COLUMN id_pagamento ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pagamento_id_pagamento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 242 (class 1259 OID 25648)
-- Name: perfil; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.perfil (
    id_perfil integer NOT NULL,
    nome character varying(50) NOT NULL,
    descricao text,
    ativo boolean DEFAULT true NOT NULL
);



--
-- TOC entry 241 (class 1259 OID 25647)
-- Name: perfil_id_perfil_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.perfil ALTER COLUMN id_perfil ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.perfil_id_perfil_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 245 (class 1259 OID 25674)
-- Name: perfil_permissao; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.perfil_permissao (
    id_perfil integer NOT NULL,
    id_permissao integer NOT NULL
);



--
-- TOC entry 244 (class 1259 OID 25663)
-- Name: permissao; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permissao (
    id_permissao integer NOT NULL,
    nome character varying(100) NOT NULL,
    descricao text
);



--
-- TOC entry 243 (class 1259 OID 25662)
-- Name: permissao_id_permissao_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.permissao ALTER COLUMN id_permissao ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.permissao_id_permissao_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 25442)
-- Name: quarto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.quarto (
    id_quarto integer NOT NULL,
    id_hotel integer NOT NULL,
    id_tipo_quarto integer NOT NULL,
    numero character varying(10) NOT NULL,
    andar integer,
    status character varying(20) DEFAULT 'disponivel'::character varying NOT NULL,
    CONSTRAINT quarto_status_check CHECK (((status)::text = ANY ((ARRAY['disponivel'::character varying, 'manutencao'::character varying, 'inativo'::character varying])::text[])))
);



--
-- TOC entry 223 (class 1259 OID 25441)
-- Name: quarto_id_quarto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.quarto ALTER COLUMN id_quarto ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.quarto_id_quarto_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 230 (class 1259 OID 25494)
-- Name: reserva; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reserva (
    id_reserva integer NOT NULL,
    id_hospede integer NOT NULL,
    data_reserva timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    checkin_previsto date NOT NULL,
    checkout_previsto date NOT NULL,
    quantidade_hospedes integer NOT NULL,
    status character varying(20) DEFAULT 'pendente'::character varying NOT NULL,
    valor_total numeric(12,2) DEFAULT 0 NOT NULL,
    observacoes text,
    CONSTRAINT ck_datas_reserva CHECK ((checkout_previsto > checkin_previsto)),
    CONSTRAINT reserva_quantidade_hospedes_check CHECK ((quantidade_hospedes > 0)),
    CONSTRAINT reserva_status_check CHECK (((status)::text = ANY ((ARRAY['pendente'::character varying, 'confirmada'::character varying, 'cancelada'::character varying, 'concluida'::character varying, 'nao_compareceu'::character varying])::text[]))),
    CONSTRAINT reserva_valor_total_check CHECK ((valor_total >= (0)::numeric))
);



--
-- TOC entry 229 (class 1259 OID 25493)
-- Name: reserva_id_reserva_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.reserva ALTER COLUMN id_reserva ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.reserva_id_reserva_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 25522)
-- Name: reserva_quarto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reserva_quarto (
    id_reserva_quarto integer NOT NULL,
    id_reserva integer NOT NULL,
    id_quarto integer NOT NULL,
    valor_diaria numeric(10,2) NOT NULL,
    quantidade_diarias integer NOT NULL,
    valor_total numeric(12,2) NOT NULL,
    CONSTRAINT reserva_quarto_quantidade_diarias_check CHECK ((quantidade_diarias > 0)),
    CONSTRAINT reserva_quarto_valor_diaria_check CHECK ((valor_diaria >= (0)::numeric)),
    CONSTRAINT reserva_quarto_valor_total_check CHECK ((valor_total >= (0)::numeric))
);



--
-- TOC entry 231 (class 1259 OID 25521)
-- Name: reserva_quarto_id_reserva_quarto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.reserva_quarto ALTER COLUMN id_reserva_quarto ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.reserva_quarto_id_reserva_quarto_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 222 (class 1259 OID 25418)
-- Name: tipo_quarto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tipo_quarto (
    id_tipo_quarto integer NOT NULL,
    id_hotel integer NOT NULL,
    nome character varying(80) NOT NULL,
    descricao text,
    capacidade integer NOT NULL,
    preco_diaria numeric(10,2) NOT NULL,
    CONSTRAINT tipo_quarto_capacidade_check CHECK ((capacidade > 0)),
    CONSTRAINT tipo_quarto_preco_diaria_check CHECK ((preco_diaria >= (0)::numeric))
);



--
-- TOC entry 221 (class 1259 OID 25417)
-- Name: tipo_quarto_id_tipo_quarto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.tipo_quarto ALTER COLUMN id_tipo_quarto ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tipo_quarto_id_tipo_quarto_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 25474)
-- Name: usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario (
    id_usuario integer NOT NULL,
    nome character varying(150) NOT NULL,
    email character varying(150) NOT NULL,
    senha_hash text NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    criado_em timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    id_perfil integer NOT NULL
);



--
-- TOC entry 227 (class 1259 OID 25473)
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.usuario ALTER COLUMN id_usuario ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.usuario_id_usuario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 3888 (class 0 OID 25625)
-- Dependencies: 240
-- Data for Name: historico_reserva; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (1, 1, 2, 'pendente', 'confirmada', '2026-08-20 10:00:00-03', 'Reserva confirmada');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (2, 1, 2, 'confirmada', 'concluida', '2026-09-03 11:00:00-03', 'Check-out realizado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (3, 2, 2, 'pendente', 'confirmada', '2026-09-01 09:00:00-03', 'Pagamento recebido');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (4, 2, 2, 'confirmada', 'concluida', '2026-09-12 10:00:00-03', 'Hospedagem concluida');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (5, 3, 3, 'pendente', 'confirmada', '2026-10-20 10:00:00-03', 'Reserva confirmada');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (6, 4, 2, 'confirmada', 'concluida', '2026-10-04 11:00:00-03', 'Check-out realizado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (7, 5, 2, 'pendente', 'confirmada', '2026-10-22 15:00:00-03', 'Pagamento recebido');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (8, 7, 2, 'pendente', 'cancelada', '2026-10-01 12:00:00-03', 'Cancelamento solicitado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (9, 8, 3, 'confirmada', 'concluida', '2026-08-12 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (10, 9, 3, 'confirmada', 'concluida', '2026-10-17 11:00:00-03', 'Check-out realizado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (11, 10, 3, 'pendente', 'confirmada', '2026-10-20 10:00:00-03', 'Pagamento aprovado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (12, 11, 3, 'confirmada', 'concluida', '2026-09-22 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (13, 13, 2, 'pendente', 'confirmada', '2026-10-25 11:00:00-03', 'Sinal recebido');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (14, 14, 2, 'pendente', 'cancelada', '2026-10-05 10:00:00-03', 'Reserva cancelada');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (15, 15, 4, 'confirmada', 'concluida', '2026-09-08 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (16, 16, 2, 'confirmada', 'concluida', '2026-10-07 11:00:00-03', 'Check-out realizado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (17, 17, 4, 'pendente', 'confirmada', '2026-10-26 10:00:00-03', 'Reserva confirmada');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (18, 20, 4, 'pendente', 'cancelada', '2026-10-10 10:00:00-03', 'Cancelamento solicitado');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (19, 21, NULL, NULL, 'pendente', '2026-11-06 19:27:37.04858-03', 'Reserva criada');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (20, 22, NULL, NULL, 'pendente', '2026-11-06 19:53:15.295606-03', 'Reserva criada');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (21, 21, NULL, 'pendente', 'confirmada', '2026-11-06 20:10:09.225277-03', 'Status alterado pelo painel administrativo');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (22, 22, NULL, 'pendente', 'cancelada', '2026-11-06 20:10:13.412329-03', 'Status alterado pelo painel administrativo');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (23, 6, NULL, 'pendente', 'confirmada', '2026-11-06 20:11:36.66588-03', 'Status alterado pelo painel administrativo');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (24, 1, NULL, 'concluida', 'confirmada', '2026-11-06 20:12:26.472376-03', 'Status alterado pelo painel administrativo');
INSERT INTO public.historico_reserva (id_historico, id_reserva, id_usuario, status_anterior, status_novo, alterado_em, observacao) OVERRIDING SYSTEM VALUE VALUES (25, 21, NULL, 'confirmada', 'cancelada', '2026-11-06 20:13:01.47265-03', 'Status alterado pelo painel administrativo');


--
-- TOC entry 3882 (class 0 OID 25549)
-- Dependencies: 234
-- Data for Name: hospedagem; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (1, 1, 2, 2, '2026-09-01 14:00:00-03', '2026-09-03 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (2, 2, 2, 2, '2026-09-01 14:00:00-03', '2026-09-03 11:00:00-03', 'Segundo quarto da reserva 1');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (3, 3, 3, 3, '2026-09-10 15:00:00-03', '2026-09-12 10:00:00-03', 'Hospedagem concluida');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (4, 5, 2, 2, '2026-10-01 14:00:00-03', '2026-10-04 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (5, 9, 3, 3, '2026-08-10 14:00:00-03', '2026-08-12 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (6, 11, 3, 3, '2026-10-15 14:00:00-03', '2026-10-17 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (7, 13, 2, 2, '2026-09-20 14:00:00-03', '2026-09-22 11:00:00-03', 'Hospedagem concluida');
INSERT INTO public.hospedagem (id_hospedagem, id_reserva_quarto, id_usuario_checkin, id_usuario_checkout, checkin_real, checkout_real, observacoes) OVERRIDING SYSTEM VALUE VALUES (8, 19, 4, 4, '2026-10-05 14:00:00-03', '2026-10-07 11:00:00-03', 'Hospedagem concluida');


--
-- TOC entry 3874 (class 0 OID 25462)
-- Dependencies: 226
-- Data for Name: hospede; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (1, 'Ana Silva', '10000000100', 'ana@email.com', '47990001001', '1995-04-12', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (2, 'Bruno Souza', '10000000200', 'bruno@email.com', '47990001002', '1990-08-21', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (3, 'Carla Oliveira', '10000000300', 'carla@email.com', '47990001003', '1988-01-15', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (4, 'Daniel Santos', '10000000400', 'daniel@email.com', '47990001004', '2000-06-30', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (5, 'Eduarda Lima', '10000000500', 'eduarda@email.com', '47990001005', '1997-09-17', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (6, 'Felipe Costa', '10000000600', 'felipe@email.com', '47990001006', '1985-03-08', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (7, 'Gabriela Alves', '10000000700', 'gabriela@email.com', '47990001007', '1993-11-22', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (8, 'Henrique Rocha', '10000000800', 'henrique@email.com', '47990001008', '1992-02-14', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (9, 'Isabela Martins', '10000000900', 'isabela@email.com', '47990001009', '2001-07-05', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (10, 'Joao Pereira', '10000001000', 'joao@email.com', '47990001010', '1987-12-19', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (11, 'Julia Ferreira', '10000001100', 'julia@email.com', '47990001011', '1999-05-11', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (12, 'Lucas Ribeiro', '10000001200', 'lucas@email.com', '47990001012', '1996-10-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (13, 'Mariana Gomes', '10000001300', 'mariana@email.com', '47990001013', '1991-04-27', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (14, 'Pedro Carvalho', '10000001400', 'pedro@email.com', '47990001014', '1989-08-09', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.hospede (id_hospede, nome, cpf, email, telefone, data_nascimento, criado_em) OVERRIDING SYSTEM VALUE VALUES (15, 'Rafaela Mendes', '10000001500', 'rafaela@email.com', '47990001015', '1998-01-25', '2026-10-27 20:00:24.667277-03');


--
-- TOC entry 3868 (class 0 OID 25400)
-- Dependencies: 220
-- Data for Name: hotel; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.hotel (id_hotel, nome, cnpj, telefone, email, endereco, cidade, estado, cep, ativo) OVERRIDING SYSTEM VALUE VALUES (1, 'Hotel Sol Dourado', '12345678000190', '4733331000', 'contato@sol.com.br', 'Rua das Flores, 100', 'Blumenau', 'SC', '89010000', true);
INSERT INTO public.hotel (id_hotel, nome, cnpj, telefone, email, endereco, cidade, estado, cep, ativo) OVERRIDING SYSTEM VALUE VALUES (2, 'Hotel Mar Azul', '22345678000190', '4833332000', 'contato@marazul.com.br', 'Avenida Beira-Mar, 200', 'Florianopolis', 'SC', '88010000', true);
INSERT INTO public.hotel (id_hotel, nome, cnpj, telefone, email, endereco, cidade, estado, cep, ativo) OVERRIDING SYSTEM VALUE VALUES (3, 'Hotel Cerrado Real', '32345678000190', '6233333000', 'contato@cerrado.com.br', 'Rua Central, 300', 'Goiania', 'GO', '74000000', true);


--
-- TOC entry 3886 (class 0 OID 25599)
-- Dependencies: 238
-- Data for Name: manutencao; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.manutencao (id_manutencao, id_quarto, id_usuario, data_inicio, data_fim, motivo, status) OVERRIDING SYSTEM VALUE VALUES (1, 8, 4, '2026-10-20 08:00:00-03', NULL, 'Reparo no sistema eletrico', 'em_andamento');
INSERT INTO public.manutencao (id_manutencao, id_quarto, id_usuario, data_inicio, data_fim, motivo, status) OVERRIDING SYSTEM VALUE VALUES (2, 24, 4, '2026-09-01 08:00:00-03', '2026-09-03 17:00:00-03', 'Pintura do quarto', 'concluida');
INSERT INTO public.manutencao (id_manutencao, id_quarto, id_usuario, data_inicio, data_fim, motivo, status) OVERRIDING SYSTEM VALUE VALUES (3, 16, 5, '2026-12-01 08:00:00-03', NULL, 'Revisao do ar-condicionado', 'aberta');
INSERT INTO public.manutencao (id_manutencao, id_quarto, id_usuario, data_inicio, data_fim, motivo, status) OVERRIDING SYSTEM VALUE VALUES (4, 23, 4, '2026-08-10 08:00:00-03', '2026-08-11 17:00:00-03', 'Reparo hidraulico', 'cancelada');


--
-- TOC entry 3884 (class 0 OID 25577)
-- Dependencies: 236
-- Data for Name: pagamento; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1200.00, 'credito', 'aprovado', 'TX-DEMO-001', '2026-08-20 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (2, 2, 500.00, 'pix', 'aprovado', 'TX-DEMO-002', '2026-09-01 09:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (3, 3, 300.00, 'pix', 'aprovado', 'TX-DEMO-003', '2026-10-20 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (4, 3, 600.00, 'credito', 'pendente', NULL, NULL, '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (5, 4, 900.00, 'debito', 'aprovado', 'TX-DEMO-005', '2026-09-25 12:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (6, 5, 900.00, 'pix', 'aprovado', 'TX-DEMO-006', '2026-10-22 15:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (7, 6, 100.00, 'pix', 'pendente', NULL, NULL, '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (8, 7, 360.00, 'credito', 'estornado', 'TX-DEMO-008', '2026-10-01 12:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (9, 8, 1800.00, 'credito', 'aprovado', 'TX-DEMO-009', '2026-08-01 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (10, 9, 400.00, 'pix', 'aprovado', 'TX-DEMO-010', '2026-10-10 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (11, 10, 1350.00, 'credito', 'aprovado', 'TX-DEMO-011', '2026-10-20 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (12, 11, 400.00, 'dinheiro', 'aprovado', 'TX-DEMO-012', '2026-09-20 14:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (13, 12, 200.00, 'pix', 'pendente', NULL, NULL, '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (14, 13, 500.00, 'pix', 'aprovado', 'TX-DEMO-014', '2026-10-25 11:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (15, 14, 400.00, 'credito', 'estornado', 'TX-DEMO-015', '2026-10-05 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (16, 15, 2100.00, 'transferencia', 'aprovado', 'TX-DEMO-016', '2026-08-25 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (17, 16, 300.00, 'pix', 'aprovado', 'TX-DEMO-017', '2026-10-01 10:00:00-03', '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (18, 17, 700.00, 'credito', 'pendente', NULL, NULL, '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (19, 18, 450.00, 'pix', 'recusado', 'TX-DEMO-019', NULL, '2026-10-27 20:00:24.667277-03');
INSERT INTO public.pagamento (id_pagamento, id_reserva, valor, metodo, status, codigo_transacao, pago_em, criado_em) OVERRIDING SYSTEM VALUE VALUES (20, 19, 1050.00, 'credito', 'aprovado', 'TX-DEMO-020', '2026-10-26 10:00:00-03', '2026-10-27 20:00:24.667277-03');


--
-- TOC entry 3890 (class 0 OID 25648)
-- Dependencies: 242
-- Data for Name: perfil; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (1, 'administrador', 'Acesso total ao sistema', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (2, 'gerente', 'Gerenciamento geral do hotel', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (3, 'gerente_comercial', 'Gerenciamento comercial e tarifário', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (4, 'recepcionista', 'Atendimento, hóspedes e reservas', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (5, 'cozinheiro', 'Operações relacionadas à cozinha', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (6, 'camareira', 'Limpeza e organização dos quartos', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (7, 'supervisor_limpeza', 'Supervisão da equipe de limpeza', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (8, 'manutencao', 'Controle de manutenção dos quartos', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (9, 'financeiro', 'Controle financeiro e pagamentos', true);
INSERT INTO public.perfil (id_perfil, nome, descricao, ativo) OVERRIDING SYSTEM VALUE VALUES (10, 'auditor', 'Consulta de informações e relatórios', true);


--
-- TOC entry 3893 (class 0 OID 25674)
-- Dependencies: 245
-- Data for Name: perfil_permissao; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 1);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 1);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 1);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 1);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 1);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 2);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 2);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (6, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (7, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (8, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 3);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 4);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 4);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 5);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 5);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 6);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 6);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (8, 6);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 7);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 7);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 7);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 7);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 7);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 8);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 8);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 8);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 9);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 9);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 9);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 10);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 10);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 10);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 11);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 11);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 11);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 11);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 11);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 12);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 12);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 12);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 13);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 13);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 13);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 14);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 14);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 14);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 14);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (9, 14);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 14);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 15);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 15);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 15);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 15);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 16);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 16);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 16);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 16);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 17);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 17);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 17);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 17);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 18);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 18);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 18);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 19);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 19);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 19);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 19);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 20);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 20);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 20);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 21);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 21);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 21);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 22);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 22);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 22);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (9, 22);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 22);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 23);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 23);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (4, 23);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (9, 23);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 24);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (9, 24);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 25);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 25);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (8, 25);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 25);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 26);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 26);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (8, 26);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 27);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 27);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (8, 27);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 28);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 28);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 28);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 29);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 29);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 30);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 30);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 31);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 31);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 32);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 32);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (3, 32);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (7, 32);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (9, 32);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 32);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 33);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 33);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (9, 33);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 33);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 34);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 34);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (6, 34);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (7, 34);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 34);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 35);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 35);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (6, 35);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (7, 35);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 36);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 36);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (7, 36);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 37);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 37);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (5, 37);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (10, 37);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (1, 38);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (2, 38);
INSERT INTO public.perfil_permissao (id_perfil, id_permissao) VALUES (5, 38);


--
-- TOC entry 3892 (class 0 OID 25663)
-- Dependencies: 244
-- Data for Name: permissao; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (1, 'hotel.visualizar', 'Visualizar informações do hotel');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (2, 'hotel.editar', 'Editar informações do hotel');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (3, 'quarto.visualizar', 'Visualizar quartos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (4, 'quarto.criar', 'Cadastrar quartos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (5, 'quarto.editar', 'Editar quartos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (6, 'quarto.alterar_status', 'Alterar status dos quartos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (7, 'tipo_quarto.visualizar', 'Visualizar categorias de quartos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (8, 'tipo_quarto.criar', 'Cadastrar categorias');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (9, 'tipo_quarto.editar', 'Editar categorias');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (10, 'tipo_quarto.editar_preco', 'Alterar preços das diárias');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (11, 'hospede.visualizar', 'Visualizar hóspedes');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (12, 'hospede.criar', 'Cadastrar hóspedes');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (13, 'hospede.editar', 'Editar hóspedes');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (14, 'reserva.visualizar', 'Visualizar reservas');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (15, 'reserva.criar', 'Criar reservas');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (16, 'reserva.editar', 'Editar reservas');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (17, 'reserva.cancelar', 'Cancelar reservas');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (18, 'reserva.alterar_status', 'Alterar status das reservas');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (19, 'hospedagem.visualizar', 'Visualizar hospedagens');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (20, 'hospedagem.checkin', 'Realizar check-in');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (21, 'hospedagem.checkout', 'Realizar check-out');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (22, 'pagamento.visualizar', 'Visualizar pagamentos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (23, 'pagamento.criar', 'Registrar pagamentos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (24, 'pagamento.estornar', 'Estornar pagamentos');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (25, 'manutencao.visualizar', 'Visualizar manutenções');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (26, 'manutencao.criar', 'Registrar manutenções');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (27, 'manutencao.editar', 'Atualizar manutenções');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (28, 'usuario.visualizar', 'Visualizar funcionários');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (29, 'usuario.criar', 'Cadastrar funcionários');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (30, 'usuario.editar', 'Editar funcionários');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (31, 'usuario.desativar', 'Desativar funcionários');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (32, 'relatorio.visualizar', 'Visualizar relatórios');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (33, 'relatorio.financeiro', 'Visualizar relatórios financeiros');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (34, 'limpeza.visualizar', 'Visualizar tarefas de limpeza');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (35, 'limpeza.atualizar', 'Atualizar status da limpeza');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (36, 'limpeza.distribuir', 'Distribuir tarefas de limpeza');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (37, 'cozinha.visualizar', 'Visualizar informações da cozinha');
INSERT INTO public.permissao (id_permissao, nome, descricao) OVERRIDING SYSTEM VALUE VALUES (38, 'cozinha.atualizar', 'Atualizar informações operacionais da cozinha');


--
-- TOC entry 3872 (class 0 OID 25442)
-- Dependencies: 224
-- Data for Name: quarto; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, '101', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (2, 1, 1, '102', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (3, 1, 1, '103', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (4, 1, 2, '201', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (5, 1, 2, '202', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (6, 1, 2, '203', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (7, 1, 1, '104', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (8, 1, 1, '105', 1, 'manutencao');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (9, 2, 3, '101', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (10, 2, 3, '102', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (11, 2, 3, '103', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (12, 2, 4, '201', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (13, 2, 4, '202', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (14, 2, 3, '104', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (15, 2, 4, '203', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (16, 2, 3, '105', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (17, 3, 5, '101', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (18, 3, 5, '102', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (19, 3, 5, '103', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (20, 3, 6, '201', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (21, 3, 6, '202', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (22, 3, 6, '203', 2, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (23, 3, 5, '104', 1, 'disponivel');
INSERT INTO public.quarto (id_quarto, id_hotel, id_tipo_quarto, numero, andar, status) OVERRIDING SYSTEM VALUE VALUES (24, 3, 5, '105', 1, 'disponivel');


--
-- TOC entry 3878 (class 0 OID 25494)
-- Dependencies: 230
-- Data for Name: reserva; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (2, 2, '2026-10-27 20:00:24.667277-03', '2026-09-10', '2026-09-12', 2, 'concluida', 500.00, 'DEMO-RES-002');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (3, 3, '2026-10-27 20:00:24.667277-03', '2026-11-05', '2026-11-08', 2, 'confirmada', 900.00, 'DEMO-RES-003');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (4, 4, '2026-10-27 20:00:24.667277-03', '2026-10-01', '2026-10-04', 2, 'concluida', 900.00, 'DEMO-RES-004');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (5, 5, '2026-10-27 20:00:24.667277-03', '2026-11-15', '2026-11-18', 3, 'confirmada', 900.00, 'DEMO-RES-005');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (7, 7, '2026-10-27 20:00:24.667277-03', '2026-12-10', '2026-12-12', 2, 'cancelada', 360.00, 'DEMO-RES-007');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (8, 8, '2026-10-27 20:00:24.667277-03', '2026-08-10', '2026-08-12', 4, 'concluida', 1800.00, 'DEMO-RES-008');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (9, 9, '2026-10-27 20:00:24.667277-03', '2026-10-15', '2026-10-17', 2, 'concluida', 400.00, 'DEMO-RES-009');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (10, 10, '2026-10-27 20:00:24.667277-03', '2026-11-01', '2026-11-04', 4, 'confirmada', 1350.00, 'DEMO-RES-010');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (11, 11, '2026-10-27 20:00:24.667277-03', '2026-09-20', '2026-09-22', 2, 'concluida', 400.00, 'DEMO-RES-011');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (12, 12, '2026-10-27 20:00:24.667277-03', '2026-12-05', '2026-12-08', 2, 'pendente', 600.00, 'DEMO-RES-012');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (13, 13, '2026-10-27 20:00:24.667277-03', '2027-01-05', '2027-01-08', 3, 'confirmada', 1350.00, 'DEMO-RES-013');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (14, 14, '2026-10-27 20:00:24.667277-03', '2026-11-20', '2026-11-22', 2, 'cancelada', 400.00, 'DEMO-RES-014');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (15, 15, '2026-10-27 20:00:24.667277-03', '2026-09-05', '2026-09-08', 4, 'concluida', 2100.00, 'DEMO-RES-015');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (16, 1, '2026-10-27 20:00:24.667277-03', '2026-10-05', '2026-10-07', 2, 'concluida', 300.00, 'DEMO-RES-016');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (17, 2, '2026-10-27 20:00:24.667277-03', '2026-11-10', '2026-11-12', 2, 'confirmada', 700.00, 'DEMO-RES-017');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (18, 3, '2026-10-27 20:00:24.667277-03', '2026-12-15', '2026-12-18', 2, 'pendente', 450.00, 'DEMO-RES-018');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (19, 4, '2026-10-27 20:00:24.667277-03', '2027-01-10', '2027-01-13', 3, 'confirmada', 1050.00, 'DEMO-RES-019');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (20, 5, '2026-10-27 20:00:24.667277-03', '2026-12-20', '2026-12-22', 2, 'cancelada', 300.00, 'DEMO-RES-020');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (22, 1, '2026-11-06 00:00:00-03', '2026-11-12', '2026-11-16', 1, 'cancelada', 600.00, NULL);
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (6, 6, '2026-10-27 20:00:24.667277-03', '2026-12-01', '2026-12-04', 2, 'confirmada', 540.00, 'DEMO-RES-006');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (1, 1, '2026-10-27 20:00:24.667277-03', '2026-09-01', '2026-09-03', 2, 'confirmada', 1200.00, 'DEMO-RES-001');
INSERT INTO public.reserva (id_reserva, id_hospede, data_reserva, checkin_previsto, checkout_previsto, quantidade_hospedes, status, valor_total, observacoes) OVERRIDING SYSTEM VALUE VALUES (21, 2, '2026-11-06 00:00:00-03', '2026-11-13', '2026-11-16', 1, 'cancelada', 450.00, NULL);


--
-- TOC entry 3880 (class 0 OID 25522)
-- Dependencies: 232
-- Data for Name: reserva_quarto; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (1, 1, 1, 300.00, 2, 600.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (2, 1, 2, 300.00, 2, 600.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (3, 2, 3, 250.00, 2, 500.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (4, 3, 4, 300.00, 3, 900.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (5, 4, 5, 300.00, 3, 900.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (6, 5, 6, 300.00, 3, 900.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (7, 6, 7, 180.00, 3, 540.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (8, 7, 3, 180.00, 2, 360.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (9, 8, 9, 450.00, 2, 900.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (10, 8, 10, 450.00, 2, 900.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (11, 9, 11, 200.00, 2, 400.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (12, 10, 12, 450.00, 3, 1350.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (13, 11, 13, 200.00, 2, 400.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (14, 12, 14, 200.00, 3, 600.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (15, 13, 15, 450.00, 3, 1350.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (16, 14, 16, 200.00, 2, 400.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (17, 15, 17, 350.00, 3, 1050.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (18, 15, 18, 350.00, 3, 1050.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (19, 16, 19, 150.00, 2, 300.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (20, 17, 20, 350.00, 2, 700.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (21, 18, 21, 150.00, 3, 450.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (22, 19, 22, 350.00, 3, 1050.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (23, 20, 23, 150.00, 2, 300.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (24, 21, 18, 150.00, 3, 450.00);
INSERT INTO public.reserva_quarto (id_reserva_quarto, id_reserva, id_quarto, valor_diaria, quantidade_diarias, valor_total) OVERRIDING SYSTEM VALUE VALUES (25, 22, 17, 150.00, 4, 600.00);


--
-- TOC entry 3870 (class 0 OID 25418)
-- Dependencies: 222
-- Data for Name: tipo_quarto; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.tipo_quarto (id_tipo_quarto, id_hotel, nome, descricao, capacidade, preco_diaria) OVERRIDING SYSTEM VALUE VALUES (1, 1, 'Standard', 'Quarto confortavel para duas pessoas', 2, 180.00);
INSERT INTO public.tipo_quarto (id_tipo_quarto, id_hotel, nome, descricao, capacidade, preco_diaria) OVERRIDING SYSTEM VALUE VALUES (2, 1, 'Luxo', 'Quarto amplo com vista panoramica', 3, 300.00);
INSERT INTO public.tipo_quarto (id_tipo_quarto, id_hotel, nome, descricao, capacidade, preco_diaria) OVERRIDING SYSTEM VALUE VALUES (3, 2, 'Standard', 'Quarto com comodidades essenciais', 2, 200.00);
INSERT INTO public.tipo_quarto (id_tipo_quarto, id_hotel, nome, descricao, capacidade, preco_diaria) OVERRIDING SYSTEM VALUE VALUES (4, 2, 'Suite', 'Suite com sala de estar', 4, 450.00);
INSERT INTO public.tipo_quarto (id_tipo_quarto, id_hotel, nome, descricao, capacidade, preco_diaria) OVERRIDING SYSTEM VALUE VALUES (5, 3, 'Economico', 'Quarto economico e funcional', 2, 150.00);
INSERT INTO public.tipo_quarto (id_tipo_quarto, id_hotel, nome, descricao, capacidade, preco_diaria) OVERRIDING SYSTEM VALUE VALUES (6, 3, 'Premium', 'Quarto premium com varanda', 4, 350.00);


--
-- TOC entry 3876 (class 0 OID 25474)
-- Dependencies: 228
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.usuario (id_usuario, nome, email, senha_hash, ativo, criado_em, id_perfil) OVERRIDING SYSTEM VALUE VALUES (1, 'Administrador', 'admin@hoteis.com', 'HASH_DEMO_NAO_UTILIZAR', true, '2026-10-27 20:00:24.667277-03', 1);
INSERT INTO public.usuario (id_usuario, nome, email, senha_hash, ativo, criado_em, id_perfil) OVERRIDING SYSTEM VALUE VALUES (5, 'Gerente 2', 'gerente2@hoteis.com', 'HASH_DEMO_NAO_UTILIZAR', true, '2026-10-27 20:00:24.667277-03', 2);
INSERT INTO public.usuario (id_usuario, nome, email, senha_hash, ativo, criado_em, id_perfil) OVERRIDING SYSTEM VALUE VALUES (4, 'Gerente 1', 'gerente1@hoteis.com', 'HASH_DEMO_NAO_UTILIZAR', true, '2026-10-27 20:00:24.667277-03', 2);
INSERT INTO public.usuario (id_usuario, nome, email, senha_hash, ativo, criado_em, id_perfil) OVERRIDING SYSTEM VALUE VALUES (3, 'Recepcionista 2', 'recepcao2@hoteis.com', 'HASH_DEMO_NAO_UTILIZAR', true, '2026-10-27 20:00:24.667277-03', 4);
INSERT INTO public.usuario (id_usuario, nome, email, senha_hash, ativo, criado_em, id_perfil) OVERRIDING SYSTEM VALUE VALUES (2, 'Recepcionista 1', 'recepcao1@hoteis.com', 'HASH_DEMO_NAO_UTILIZAR', true, '2026-10-27 20:00:24.667277-03', 4);


--
-- TOC entry 3900 (class 0 OID 0)
-- Dependencies: 239
-- Name: historico_reserva_id_historico_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.historico_reserva_id_historico_seq', 25, true);


--
-- TOC entry 3901 (class 0 OID 0)
-- Dependencies: 233
-- Name: hospedagem_id_hospedagem_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.hospedagem_id_hospedagem_seq', 8, true);


--
-- TOC entry 3902 (class 0 OID 0)
-- Dependencies: 225
-- Name: hospede_id_hospede_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.hospede_id_hospede_seq', 15, true);


--
-- TOC entry 3903 (class 0 OID 0)
-- Dependencies: 219
-- Name: hotel_id_hotel_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.hotel_id_hotel_seq', 3, true);


--
-- TOC entry 3904 (class 0 OID 0)
-- Dependencies: 237
-- Name: manutencao_id_manutencao_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.manutencao_id_manutencao_seq', 4, true);


--
-- TOC entry 3905 (class 0 OID 0)
-- Dependencies: 235
-- Name: pagamento_id_pagamento_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pagamento_id_pagamento_seq', 20, true);


--
-- TOC entry 3906 (class 0 OID 0)
-- Dependencies: 241
-- Name: perfil_id_perfil_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.perfil_id_perfil_seq', 10, true);


--
-- TOC entry 3907 (class 0 OID 0)
-- Dependencies: 243
-- Name: permissao_id_permissao_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permissao_id_permissao_seq', 38, true);


--
-- TOC entry 3908 (class 0 OID 0)
-- Dependencies: 223
-- Name: quarto_id_quarto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.quarto_id_quarto_seq', 24, true);


--
-- TOC entry 3909 (class 0 OID 0)
-- Dependencies: 229
-- Name: reserva_id_reserva_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.reserva_id_reserva_seq', 22, true);


--
-- TOC entry 3910 (class 0 OID 0)
-- Dependencies: 231
-- Name: reserva_quarto_id_reserva_quarto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.reserva_quarto_id_reserva_quarto_seq', 25, true);


--
-- TOC entry 3911 (class 0 OID 0)
-- Dependencies: 221
-- Name: tipo_quarto_id_tipo_quarto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tipo_quarto_id_tipo_quarto_seq', 6, true);


--
-- TOC entry 3912 (class 0 OID 0)
-- Dependencies: 227
-- Name: usuario_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuario_id_usuario_seq', 5, true);


--
-- TOC entry 3693 (class 2606 OID 25636)
-- Name: historico_reserva historico_reserva_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historico_reserva
    ADD CONSTRAINT historico_reserva_pkey PRIMARY KEY (id_historico);


--
-- TOC entry 3685 (class 2606 OID 25560)
-- Name: hospedagem hospedagem_id_reserva_quarto_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospedagem
    ADD CONSTRAINT hospedagem_id_reserva_quarto_key UNIQUE (id_reserva_quarto);


--
-- TOC entry 3687 (class 2606 OID 25558)
-- Name: hospedagem hospedagem_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospedagem
    ADD CONSTRAINT hospedagem_pkey PRIMARY KEY (id_hospedagem);


--
-- TOC entry 3671 (class 2606 OID 25472)
-- Name: hospede hospede_cpf_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospede
    ADD CONSTRAINT hospede_cpf_key UNIQUE (cpf);


--
-- TOC entry 3673 (class 2606 OID 25470)
-- Name: hospede hospede_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospede
    ADD CONSTRAINT hospede_pkey PRIMARY KEY (id_hospede);


--
-- TOC entry 3657 (class 2606 OID 25416)
-- Name: hotel hotel_cnpj_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hotel
    ADD CONSTRAINT hotel_cnpj_key UNIQUE (cnpj);


--
-- TOC entry 3659 (class 2606 OID 25414)
-- Name: hotel hotel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hotel
    ADD CONSTRAINT hotel_pkey PRIMARY KEY (id_hotel);


--
-- TOC entry 3691 (class 2606 OID 25613)
-- Name: manutencao manutencao_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manutencao
    ADD CONSTRAINT manutencao_pkey PRIMARY KEY (id_manutencao);


--
-- TOC entry 3689 (class 2606 OID 25592)
-- Name: pagamento pagamento_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagamento
    ADD CONSTRAINT pagamento_pkey PRIMARY KEY (id_pagamento);


--
-- TOC entry 3695 (class 2606 OID 25660)
-- Name: perfil perfil_nome_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.perfil
    ADD CONSTRAINT perfil_nome_key UNIQUE (nome);


--
-- TOC entry 3703 (class 2606 OID 25680)
-- Name: perfil_permissao perfil_permissao_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.perfil_permissao
    ADD CONSTRAINT perfil_permissao_pkey PRIMARY KEY (id_perfil, id_permissao);


--
-- TOC entry 3697 (class 2606 OID 25658)
-- Name: perfil perfil_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.perfil
    ADD CONSTRAINT perfil_pkey PRIMARY KEY (id_perfil);


--
-- TOC entry 3699 (class 2606 OID 25673)
-- Name: permissao permissao_nome_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissao
    ADD CONSTRAINT permissao_nome_key UNIQUE (nome);


--
-- TOC entry 3701 (class 2606 OID 25671)
-- Name: permissao permissao_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissao
    ADD CONSTRAINT permissao_pkey PRIMARY KEY (id_permissao);


--
-- TOC entry 3667 (class 2606 OID 25453)
-- Name: quarto quarto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quarto
    ADD CONSTRAINT quarto_pkey PRIMARY KEY (id_quarto);


--
-- TOC entry 3679 (class 2606 OID 25515)
-- Name: reserva reserva_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reserva
    ADD CONSTRAINT reserva_pkey PRIMARY KEY (id_reserva);


--
-- TOC entry 3681 (class 2606 OID 25535)
-- Name: reserva_quarto reserva_quarto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reserva_quarto
    ADD CONSTRAINT reserva_quarto_pkey PRIMARY KEY (id_reserva_quarto);


--
-- TOC entry 3661 (class 2606 OID 25431)
-- Name: tipo_quarto tipo_quarto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipo_quarto
    ADD CONSTRAINT tipo_quarto_pkey PRIMARY KEY (id_tipo_quarto);


--
-- TOC entry 3663 (class 2606 OID 25435)
-- Name: tipo_quarto up_tipo_hotel; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipo_quarto
    ADD CONSTRAINT up_tipo_hotel UNIQUE (id_tipo_quarto, id_hotel);


--
-- TOC entry 3669 (class 2606 OID 25455)
-- Name: quarto uq_quarto_numero_hotel; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quarto
    ADD CONSTRAINT uq_quarto_numero_hotel UNIQUE (id_hotel, numero);


--
-- TOC entry 3683 (class 2606 OID 25537)
-- Name: reserva_quarto uq_reserva_quarto; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reserva_quarto
    ADD CONSTRAINT uq_reserva_quarto UNIQUE (id_reserva, id_quarto);


--
-- TOC entry 3665 (class 2606 OID 25433)
-- Name: tipo_quarto uq_tipo_nome_hotel; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipo_quarto
    ADD CONSTRAINT uq_tipo_nome_hotel UNIQUE (id_hotel, nome);


--
-- TOC entry 3675 (class 2606 OID 25492)
-- Name: usuario usuario_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_email_key UNIQUE (email);


--
-- TOC entry 3677 (class 2606 OID 25490)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 3716 (class 2606 OID 25637)
-- Name: historico_reserva fk_historico_reserva; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historico_reserva
    ADD CONSTRAINT fk_historico_reserva FOREIGN KEY (id_reserva) REFERENCES public.reserva(id_reserva);


--
-- TOC entry 3717 (class 2606 OID 25642)
-- Name: historico_reserva fk_historico_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historico_reserva
    ADD CONSTRAINT fk_historico_usuario FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 3710 (class 2606 OID 25561)
-- Name: hospedagem fk_hospedagem_reserva_quarto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospedagem
    ADD CONSTRAINT fk_hospedagem_reserva_quarto FOREIGN KEY (id_reserva_quarto) REFERENCES public.reserva_quarto(id_reserva_quarto);


--
-- TOC entry 3711 (class 2606 OID 25566)
-- Name: hospedagem fk_hospedagem_usuario_checkin; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospedagem
    ADD CONSTRAINT fk_hospedagem_usuario_checkin FOREIGN KEY (id_usuario_checkin) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 3712 (class 2606 OID 25571)
-- Name: hospedagem fk_hospedagem_usuario_checkout; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospedagem
    ADD CONSTRAINT fk_hospedagem_usuario_checkout FOREIGN KEY (id_usuario_checkout) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 3714 (class 2606 OID 25614)
-- Name: manutencao fk_manutencao_quarto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manutencao
    ADD CONSTRAINT fk_manutencao_quarto FOREIGN KEY (id_quarto) REFERENCES public.quarto(id_quarto);


--
-- TOC entry 3715 (class 2606 OID 25619)
-- Name: manutencao fk_manutencao_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manutencao
    ADD CONSTRAINT fk_manutencao_usuario FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario);


--
-- TOC entry 3713 (class 2606 OID 25593)
-- Name: pagamento fk_pagamento_reserva; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagamento
    ADD CONSTRAINT fk_pagamento_reserva FOREIGN KEY (id_reserva) REFERENCES public.reserva(id_reserva);


--
-- TOC entry 3718 (class 2606 OID 25681)
-- Name: perfil_permissao fk_pp_perfil; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.perfil_permissao
    ADD CONSTRAINT fk_pp_perfil FOREIGN KEY (id_perfil) REFERENCES public.perfil(id_perfil);


--
-- TOC entry 3719 (class 2606 OID 25686)
-- Name: perfil_permissao fk_pp_permissao; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.perfil_permissao
    ADD CONSTRAINT fk_pp_permissao FOREIGN KEY (id_permissao) REFERENCES public.permissao(id_permissao);


--
-- TOC entry 3705 (class 2606 OID 25456)
-- Name: quarto fk_quarto_tipo_hotel; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quarto
    ADD CONSTRAINT fk_quarto_tipo_hotel FOREIGN KEY (id_tipo_quarto, id_hotel) REFERENCES public.tipo_quarto(id_tipo_quarto, id_hotel);


--
-- TOC entry 3707 (class 2606 OID 25516)
-- Name: reserva fk_reserva_hospede; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reserva
    ADD CONSTRAINT fk_reserva_hospede FOREIGN KEY (id_hospede) REFERENCES public.hospede(id_hospede);


--
-- TOC entry 3708 (class 2606 OID 25543)
-- Name: reserva_quarto fk_rq_quarto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reserva_quarto
    ADD CONSTRAINT fk_rq_quarto FOREIGN KEY (id_quarto) REFERENCES public.quarto(id_quarto);


--
-- TOC entry 3709 (class 2606 OID 25538)
-- Name: reserva_quarto fk_rq_reserva; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reserva_quarto
    ADD CONSTRAINT fk_rq_reserva FOREIGN KEY (id_reserva) REFERENCES public.reserva(id_reserva);


--
-- TOC entry 3704 (class 2606 OID 25436)
-- Name: tipo_quarto fk_tipo_hotel; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipo_quarto
    ADD CONSTRAINT fk_tipo_hotel FOREIGN KEY (id_hotel) REFERENCES public.hotel(id_hotel);


--
-- TOC entry 3706 (class 2606 OID 25692)
-- Name: usuario fk_usuario_perfil; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk_usuario_perfil FOREIGN KEY (id_perfil) REFERENCES public.perfil(id_perfil);


-- Completed on 2026-11-27 20:03:24 -03

--
-- PostgreSQL database dump complete
--


