-- =============================================================================
-- EventOS (Marco 2 - OCRA) - Plano de Otimizacao 1: Indexacao Simples em FKs
-- Estrategia: Indices B-Tree de coluna unica sobre chaves estrangeiras (ce_*)
-- usadas nas juncoes (JOIN) e subconsultas (EXISTS/NOT EXISTS) de Q01-Q10 e Q31-Q40.
-- Padrao portavel (sem IF NOT EXISTS, qualificacao explicita eventos.*)
-- =============================================================================

CREATE INDEX idx_p1_edicao_evento          ON eventos.tbl_edicao_evento (ce_evento);
CREATE INDEX idx_p1_inscricao_edicao       ON eventos.tbl_inscricao (ce_edicao);
CREATE INDEX idx_p1_inscricao_categoria    ON eventos.tbl_inscricao (ce_categoria);
CREATE INDEX idx_p1_inscricao_pessoa       ON eventos.tbl_inscricao (ce_pessoa);
CREATE INDEX idx_p1_inscricao_preco        ON eventos.tbl_inscricao (ce_preco);
CREATE INDEX idx_p1_pagamento_inscricao    ON eventos.tbl_pagamento (ce_inscricao);
CREATE INDEX idx_p1_doc_inscricao          ON eventos.tbl_documento_comprovacao (ce_inscricao);
CREATE INDEX idx_p1_atividade_edicao       ON eventos.tbl_atividade (ce_edicao);
CREATE INDEX idx_p1_insativ_atividade      ON eventos.tbl_inscricao_atividade (ce_atividade);
CREATE INDEX idx_p1_insativ_inscricao      ON eventos.tbl_inscricao_atividade (ce_inscricao);
CREATE INDEX idx_p1_vinculo_instituicao    ON eventos.tbl_vinculo_institucional (ce_instituicao);
CREATE INDEX idx_p1_vinculo_pessoa         ON eventos.tbl_vinculo_institucional (ce_pessoa);
CREATE INDEX idx_p1_instituicao_uf         ON eventos.tbl_instituicao (uf_instituicao);
CREATE INDEX idx_p1_item_inscricao         ON eventos.tbl_item_financeiro (ce_inscricao);
CREATE INDEX idx_p1_item_uso_beneficio     ON eventos.tbl_item_financeiro (ce_uso_beneficio);
CREATE INDEX idx_p1_trabalho_edicao        ON eventos.tbl_trabalho (ce_edicao);
CREATE INDEX idx_p1_cobertura_trabalho     ON eventos.tbl_cobertura_trabalho (ce_trabalho);
CREATE INDEX idx_p1_cobertura_inscricao    ON eventos.tbl_cobertura_trabalho (ce_inscricao);
CREATE INDEX idx_p1_presenca_inscricao     ON eventos.tbl_presenca (ce_inscricao);
CREATE INDEX idx_p1_beneficio_instituicao  ON eventos.tbl_beneficio_institucional (ce_instituicao);
CREATE INDEX idx_p1_uso_beneficio          ON eventos.tbl_uso_beneficio (ce_beneficio);
CREATE INDEX idx_p1_hist_inscricao         ON eventos.tbl_historico_status_inscricao (ce_inscricao);
CREATE INDEX idx_p1_hist_usuario           ON eventos.tbl_historico_status_inscricao (ce_usuario_responsavel);
CREATE INDEX idx_p1_cancelamento_inscricao ON eventos.tbl_cancelamento (ce_inscricao);
CREATE INDEX idx_p1_espera_atividade       ON eventos.tbl_lista_espera (ce_atividade);
CREATE INDEX idx_p1_patrocinio_edicao      ON eventos.tbl_patrocinio (ce_edicao);
CREATE INDEX idx_p1_patrocinio_instituicao ON eventos.tbl_patrocinio (ce_instituicao);
CREATE INDEX idx_p1_associacao_pessoa      ON eventos.tbl_associacao_sbtc (ce_pessoa);
