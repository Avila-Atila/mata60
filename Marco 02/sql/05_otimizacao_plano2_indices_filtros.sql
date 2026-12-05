-- =============================================================================
-- EventOS (Marco 2 - OCRA) - Plano de Otimizacao 2: FKs + Colunas de Filtragem
-- Estrategia: Indices B-Tree simples em FKs criticas combinados com indices
-- dedicados sobre atributos de predicados WHERE (status, tipo, UF, flags, valor),
-- habilitando Index Scans e Bitmap Index Scans / BitmapAnd no otimizador.
-- =============================================================================

-- Indices de chaves estrangeiras (juncoes)
CREATE INDEX idx_p2_edicao_evento          ON eventos.tbl_edicao_evento (ce_evento);
CREATE INDEX idx_p2_inscricao_edicao       ON eventos.tbl_inscricao (ce_edicao);
CREATE INDEX idx_p2_inscricao_categoria    ON eventos.tbl_inscricao (ce_categoria);
CREATE INDEX idx_p2_inscricao_pessoa       ON eventos.tbl_inscricao (ce_pessoa);
CREATE INDEX idx_p2_pagamento_inscricao    ON eventos.tbl_pagamento (ce_inscricao);
CREATE INDEX idx_p2_doc_inscricao          ON eventos.tbl_documento_comprovacao (ce_inscricao);
CREATE INDEX idx_p2_atividade_edicao       ON eventos.tbl_atividade (ce_edicao);
CREATE INDEX idx_p2_insativ_atividade      ON eventos.tbl_inscricao_atividade (ce_atividade);
CREATE INDEX idx_p2_insativ_inscricao      ON eventos.tbl_inscricao_atividade (ce_inscricao);
CREATE INDEX idx_p2_vinculo_instituicao    ON eventos.tbl_vinculo_institucional (ce_instituicao);
CREATE INDEX idx_p2_vinculo_pessoa         ON eventos.tbl_vinculo_institucional (ce_pessoa);
CREATE INDEX idx_p2_item_inscricao         ON eventos.tbl_item_financeiro (ce_inscricao);
CREATE INDEX idx_p2_item_uso_beneficio     ON eventos.tbl_item_financeiro (ce_uso_beneficio);
CREATE INDEX idx_p2_trabalho_edicao        ON eventos.tbl_trabalho (ce_edicao);
CREATE INDEX idx_p2_cobertura_trabalho     ON eventos.tbl_cobertura_trabalho (ce_trabalho);
CREATE INDEX idx_p2_presenca_inscricao     ON eventos.tbl_presenca (ce_inscricao);
CREATE INDEX idx_p2_beneficio_instituicao  ON eventos.tbl_beneficio_institucional (ce_instituicao);
CREATE INDEX idx_p2_uso_beneficio          ON eventos.tbl_uso_beneficio (ce_beneficio);
CREATE INDEX idx_p2_hist_usuario           ON eventos.tbl_historico_status_inscricao (ce_usuario_responsavel);
CREATE INDEX idx_p2_cancelamento_inscricao ON eventos.tbl_cancelamento (ce_inscricao);
CREATE INDEX idx_p2_espera_atividade       ON eventos.tbl_lista_espera (ce_atividade);
CREATE INDEX idx_p2_patrocinio_edicao      ON eventos.tbl_patrocinio (ce_edicao);
CREATE INDEX idx_p2_associacao_pessoa      ON eventos.tbl_associacao_sbtc (ce_pessoa);

-- Indices de colunas de filtragem (WHERE)
CREATE INDEX idx_p2_edicao_uf              ON eventos.tbl_edicao_evento (uf_evento);
CREATE INDEX idx_p2_edicao_modalidade      ON eventos.tbl_edicao_evento (modalidade_evento);
CREATE INDEX idx_p2_inscricao_status       ON eventos.tbl_inscricao (status_inscricao);
CREATE INDEX idx_p2_inscricao_valor        ON eventos.tbl_inscricao (vl_total_inscricao);
CREATE INDEX idx_p2_pagamento_status       ON eventos.tbl_pagamento (status_pagamento);
CREATE INDEX idx_p2_pagamento_tipo         ON eventos.tbl_pagamento (tp_pagamento);
CREATE INDEX idx_p2_doc_status             ON eventos.tbl_documento_comprovacao (status_documento);
CREATE INDEX idx_p2_atividade_tipo         ON eventos.tbl_atividade (tp_atividade);
CREATE INDEX idx_p2_insativ_status         ON eventos.tbl_inscricao_atividade (status_item);
CREATE INDEX idx_p2_instituicao_uf         ON eventos.tbl_instituicao (uf_instituicao);
CREATE INDEX idx_p2_instituicao_sbtc       ON eventos.tbl_instituicao (ind_associada_sbtc);
CREATE INDEX idx_p2_uf_regiao              ON eventos.tbl_uf (nm_regiao);
CREATE INDEX idx_p2_item_tipo              ON eventos.tbl_item_financeiro (tp_item);
CREATE INDEX idx_p2_item_estornado         ON eventos.tbl_item_financeiro (ind_estornado);
CREATE INDEX idx_p2_trabalho_status        ON eventos.tbl_trabalho (status_trabalho);
CREATE INDEX idx_p2_trabalho_tipo          ON eventos.tbl_trabalho (tp_trabalho);
CREATE INDEX idx_p2_cobertura_status       ON eventos.tbl_cobertura_trabalho (status_cobertura);
CREATE INDEX idx_p2_presenca_origem        ON eventos.tbl_presenca (tp_origem_registro);
CREATE INDEX idx_p2_hist_status_novo       ON eventos.tbl_historico_status_inscricao (status_novo);
CREATE INDEX idx_p2_usuario_perfil         ON eventos.tbl_usuario_admin (tp_perfil);
CREATE INDEX idx_p2_espera_status          ON eventos.tbl_lista_espera (status_espera);
CREATE INDEX idx_p2_patrocinio_cota        ON eventos.tbl_patrocinio (tp_cota);
CREATE INDEX idx_p2_avaliacao_nota         ON eventos.tbl_avaliacao_atividade (nr_nota);
CREATE INDEX idx_p2_categoria_comprovacao  ON eventos.tbl_categoria_inscricao (ind_exige_comprovacao);
