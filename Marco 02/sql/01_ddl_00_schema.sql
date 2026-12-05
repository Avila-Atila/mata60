-- =============================================================================
-- EventOS (Marco 2 - OCRA) - DDL 00: Esquema, Domínios e Tabelas de Referência
-- Padrão: ISO/IEC 9075 (SQL ANSI) | Compatível com PostgreSQL 16/17/18 + pgAdmin
-- =============================================================================

CREATE SCHEMA eventos;

CREATE DOMAIN eventos.dm_pais AS CHAR(2);

CREATE DOMAIN eventos.dm_uf AS CHAR(2);

CREATE DOMAIN eventos.dm_valor AS NUMERIC(12,2)
    CONSTRAINT ck_dm_valor CHECK (VALUE >= 0);

CREATE DOMAIN eventos.dm_percentual AS NUMERIC(5,2)
    CONSTRAINT ck_dm_percentual CHECK (VALUE BETWEEN 0 AND 100);

CREATE TABLE eventos.tbl_pais (
    cp_cd_pais      eventos.dm_pais NOT NULL,
    nm_pais         VARCHAR(100) NOT NULL,
    CONSTRAINT pk_pais PRIMARY KEY (cp_cd_pais),
    CONSTRAINT uq_pais_nome UNIQUE (nm_pais)
);

CREATE TABLE eventos.tbl_uf (
    cp_cd_uf        eventos.dm_uf NOT NULL,
    ce_pais         eventos.dm_pais NOT NULL DEFAULT 'BR',
    nm_uf           VARCHAR(60) NOT NULL,
    nm_regiao       VARCHAR(20) NOT NULL,
    CONSTRAINT pk_uf PRIMARY KEY (cp_cd_uf),
    CONSTRAINT fk_uf_pais FOREIGN KEY (ce_pais) REFERENCES eventos.tbl_pais (cp_cd_pais),
    CONSTRAINT uq_uf_nome UNIQUE (nm_uf),
    CONSTRAINT ck_uf_pais CHECK (ce_pais = 'BR'),
    CONSTRAINT ck_uf_regiao CHECK (nm_regiao IN ('NORTE','NORDESTE','CENTRO-OESTE','SUDESTE','SUL'))
);
