-- Plano de Otimização 2: Indexação (Q01 a Q10 e Q31 a Q40)
-- Criação de índices B-Tree nas chaves estrangeiras e colunas usadas nos filtros (WHERE)

SET search_path TO eventos;

-- Índices para tbl_inscricao (usados em Q01, Q02, Q03, Q05, Q06, Q08, Q31, Q33, Q36, Q37, Q38, Q40)
CREATE INDEX IF NOT EXISTS idx_inscricao_edicao ON tbl_inscricao (ce_edicao);
CREATE INDEX IF NOT EXISTS idx_inscricao_categoria ON tbl_inscricao (ce_categoria);
CREATE INDEX IF NOT EXISTS idx_inscricao_pessoa ON tbl_inscricao (ce_pessoa);
CREATE INDEX IF NOT EXISTS idx_inscricao_status ON tbl_inscricao (status_inscricao);
CREATE INDEX IF NOT EXISTS idx_inscricao_valor ON tbl_inscricao (vl_total_inscricao);

-- Índices para tbl_edicao_evento (usados em Q01, Q03, Q08, Q31, Q37, Q38, Q39, Q40)
CREATE INDEX IF NOT EXISTS idx_edicao_evento_fk ON tbl_edicao_evento (ce_evento);
CREATE INDEX IF NOT EXISTS idx_edicao_modalidade_uf ON tbl_edicao_evento (modalidade_evento, uf_evento);
CREATE INDEX IF NOT EXISTS idx_edicao_uf ON tbl_edicao_evento (uf_evento);

-- Índices para tbl_pagamento (usados em Q02, Q31, Q38)
CREATE INDEX IF NOT EXISTS idx_pagamento_inscricao ON tbl_pagamento (ce_inscricao);
CREATE INDEX IF NOT EXISTS idx_pagamento_status_tipo ON tbl_pagamento (status_pagamento, tp_pagamento);

-- Índices para tbl_documento_comprovacao (usados em Q03, Q37)
CREATE INDEX IF NOT EXISTS idx_documento_inscricao ON tbl_documento_comprovacao (ce_inscricao);
CREATE INDEX IF NOT EXISTS idx_documento_status ON tbl_documento_comprovacao (status_documento);

-- Índices para tbl_atividade e tbl_inscricao_atividade (usados em Q04, Q34, Q39)
CREATE INDEX IF NOT EXISTS idx_atividade_edicao_tipo ON tbl_atividade (ce_edicao, tp_atividade);
CREATE INDEX IF NOT EXISTS idx_insativ_atividade_status ON tbl_inscricao_atividade (ce_atividade, status_item);
CREATE INDEX IF NOT EXISTS idx_insativ_inscricao ON tbl_inscricao_atividade (ce_inscricao);

-- Índices para tbl_instituicao e tbl_vinculo_institucional (usados em Q05, Q09)
CREATE INDEX IF NOT EXISTS idx_instituicao_uf_sbtc ON tbl_instituicao (uf_instituicao, ind_associada_sbtc);
CREATE INDEX IF NOT EXISTS idx_vinculo_instituicao ON tbl_vinculo_institucional (ce_instituicao);
CREATE INDEX IF NOT EXISTS idx_vinculo_pessoa ON tbl_vinculo_institucional (ce_pessoa);

-- Índices para tbl_item_financeiro (usados em Q06, Q35, Q40)
CREATE INDEX IF NOT EXISTS idx_item_fin_inscricao ON tbl_item_financeiro (ce_inscricao);
CREATE INDEX IF NOT EXISTS idx_item_fin_tipo ON tbl_item_financeiro (tp_item, ind_estornado);
CREATE INDEX IF NOT EXISTS idx_item_fin_uso_beneficio ON tbl_item_financeiro (ce_uso_beneficio);

-- Índices para tbl_trabalho e tbl_cobertura_trabalho (usados em Q07, Q32)
CREATE INDEX IF NOT EXISTS idx_trabalho_edicao_status ON tbl_trabalho (ce_edicao, status_trabalho, tp_trabalho);
CREATE INDEX IF NOT EXISTS idx_cobertura_trabalho_status ON tbl_cobertura_trabalho (ce_trabalho, status_cobertura);
CREATE INDEX IF NOT EXISTS idx_cobertura_inscricao ON tbl_cobertura_trabalho (ce_inscricao);

-- Índices para tbl_presenca, tbl_lista_espera, tbl_beneficio, tbl_historico, tbl_cancelamento, tbl_patrocinio e tbl_associacao_sbtc
CREATE INDEX IF NOT EXISTS idx_presenca_inscricao ON tbl_presenca (ce_inscricao);
CREATE INDEX IF NOT EXISTS idx_beneficio_instituicao ON tbl_beneficio_institucional (ce_instituicao);
CREATE INDEX IF NOT EXISTS idx_uso_beneficio_fk ON tbl_uso_beneficio (ce_beneficio, ce_inscricao);
CREATE INDEX IF NOT EXISTS idx_historico_usuario ON tbl_historico_status_inscricao (ce_usuario_responsavel, status_novo);
CREATE INDEX IF NOT EXISTS idx_cancelamento_inscricao ON tbl_cancelamento (ce_inscricao);
CREATE INDEX IF NOT EXISTS idx_lista_espera_ativ_status ON tbl_lista_espera (ce_atividade, status_espera);
CREATE INDEX IF NOT EXISTS idx_patrocinio_edicao ON tbl_patrocinio (ce_edicao);
CREATE INDEX IF NOT EXISTS idx_associacao_pessoa ON tbl_associacao_sbtc (ce_pessoa);

ANALYZE;
