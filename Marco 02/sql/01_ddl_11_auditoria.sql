CREATE TABLE tbl_auditoria (
    cp_id_auditoria     BIGINT GENERATED ALWAYS AS IDENTITY,
    nm_tabela           VARCHAR(63) NOT NULL,
    cd_registro         VARCHAR(40) NOT NULL,
    tp_operacao         VARCHAR(6) NOT NULL,
    dt_operacao         TIMESTAMP NOT NULL DEFAULT LOCALTIMESTAMP,
    ce_usuario          BIGINT,
    nm_usuario_banco    VARCHAR(63) NOT NULL DEFAULT CURRENT_USER,
    nm_campo_alterado   VARCHAR(63),
    vl_anterior         TEXT,
    vl_novo             TEXT,
    CONSTRAINT pk_auditoria PRIMARY KEY (cp_id_auditoria),
    CONSTRAINT fk_auditoria_usuario FOREIGN KEY (ce_usuario) REFERENCES tbl_usuario_admin (cp_id_usuario),
    CONSTRAINT ck_auditoria_operacao CHECK (tp_operacao IN ('INSERT','UPDATE','DELETE'))
);
