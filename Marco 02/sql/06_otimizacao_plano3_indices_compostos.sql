-- =============================================================================
-- EventOS (Marco 2 - OCRA) - Plano de Otimizacao 3: Indices Compostos e Cobertura
-- Estrategia: Indices B-Tree compostos ordenados por seletividade
-- (predicado de igualdade -> chave de juncao/agrupamento -> colunas projetadas),
-- habilitando Index-Only Scans (reducao de acessos a heap) e evitando ordenacoes.
-- Sintaxe 100% portavel em padrao SQL (CREATE INDEX ... ON tbl (c1, c2, ...)).
-- =============================================================================

-- Q01, Q03, Q08, Q31, Q33, Q37, Q38, Q39: Edicoes filtradas por UF/modalidade
CREATE INDEX idx_p3_edicao_uf_mod_cob
    ON eventos.tbl_edicao_evento (uf_evento, modalidade_evento, cp_id_edicao, ce_evento, ano_edicao, cidade_evento);

-- Q01, Q02, Q03, Q05, Q06, Q08, Q10, Q31, Q33, Q36, Q37, Q38, Q40: Inscricoes por edicao/status/pessoa/valor
CREATE INDEX idx_p3_inscricao_ed_st_cob
    ON eventos.tbl_inscricao (ce_edicao, status_inscricao, cp_id_inscricao, ce_categoria, vl_total_inscricao);
CREATE INDEX idx_p3_inscricao_st_vl_cob
    ON eventos.tbl_inscricao (status_inscricao, vl_total_inscricao, ce_edicao, ce_categoria, cp_id_inscricao);
CREATE INDEX idx_p3_inscricao_pes_st_cob
    ON eventos.tbl_inscricao (ce_pessoa, status_inscricao, cp_id_inscricao, ce_edicao, dt_inscricao);
CREATE INDEX idx_p3_inscricao_cat_st_cob
    ON eventos.tbl_inscricao (ce_categoria, status_inscricao, cp_id_inscricao, ce_edicao);

-- Q02, Q31, Q38: Pagamentos por status/tipo/inscricao/valor (Index-Only Scan)
CREATE INDEX idx_p3_pag_st_tp_ins_vl
    ON eventos.tbl_pagamento (status_pagamento, tp_pagamento, ce_inscricao, vl_pagamento, cp_id_pagamento);
CREATE INDEX idx_p3_pag_ins_st_vl
    ON eventos.tbl_pagamento (ce_inscricao, status_pagamento, vl_pagamento, cp_id_pagamento);

-- Q03, Q37: Documentos por status/inscricao/tipo (Index-Only Scan)
CREATE INDEX idx_p3_doc_st_ins_tp
    ON eventos.tbl_documento_comprovacao (status_documento, ce_inscricao, tp_documento, cp_id_documento);
CREATE INDEX idx_p3_doc_ins_st
    ON eventos.tbl_documento_comprovacao (ce_inscricao, status_documento);

-- Q04, Q34, Q39: Atividades e matriculas em atividades (cobertura completa)
CREATE INDEX idx_p3_ativ_tp_adic_cob
    ON eventos.tbl_atividade (tp_atividade, ind_inscricao_adicional, cp_id_atividade, ce_edicao, nr_capacidade);
CREATE INDEX idx_p3_insativ_at_st_cob
    ON eventos.tbl_inscricao_atividade (ce_atividade, status_item, cp_id_inscricao_atividade, ce_inscricao, vl_cobrado);
CREATE INDEX idx_p3_insativ_id_ins_at
    ON eventos.tbl_inscricao_atividade (cp_id_inscricao_atividade, ce_inscricao, ce_atividade);

-- Q05, Q09: Regiao/UF, Instituicoes e Vinculos (cobertura completa)
CREATE INDEX idx_p3_uf_regiao_cd
    ON eventos.tbl_uf (nm_regiao, cp_cd_uf);
CREATE INDEX idx_p3_inst_uf_sbtc_cob
    ON eventos.tbl_instituicao (uf_instituicao, ind_associada_sbtc, cp_id_instituicao, sg_instituicao, tp_instituicao);
CREATE INDEX idx_p3_vinculo_inst_pes
    ON eventos.tbl_vinculo_institucional (ce_instituicao, ce_pessoa);

-- Q06, Q35, Q40: Itens financeiros (cobertura completa para somatorio sem heap fetch)
CREATE INDEX idx_p3_item_tp_est_ins_vl
    ON eventos.tbl_item_financeiro (tp_item, ind_estornado, ce_inscricao, vl_item, cp_id_item);
CREATE INDEX idx_p3_item_uso_tp_est
    ON eventos.tbl_item_financeiro (ce_uso_beneficio, tp_item, ind_estornado);
CREATE INDEX idx_p3_item_ins_est_vl
    ON eventos.tbl_item_financeiro (ce_inscricao, ind_estornado, vl_item, cp_id_item);

-- Q07, Q32: Trabalhos, autoria e cobertura
CREATE INDEX idx_p3_trab_st_tp_ed
    ON eventos.tbl_trabalho (status_trabalho, tp_trabalho, ce_edicao, cp_id_trabalho);
CREATE INDEX idx_p3_cob_tr_st_ins
    ON eventos.tbl_cobertura_trabalho (ce_trabalho, status_cobertura, ce_inscricao);
CREATE INDEX idx_p3_autoria_tr_pes
    ON eventos.tbl_autoria (ce_trabalho, ce_pessoa);

-- Q08, Q33, Q39: Credenciamento e Presenca (cobertura completa)
CREATE INDEX idx_p3_pres_ins_orig_id
    ON eventos.tbl_presenca (ce_inscricao, tp_origem_registro, cp_id_presenca);
CREATE INDEX idx_p3_pres_orig_ins_id
    ON eventos.tbl_presenca (tp_origem_registro, ce_inscricao, cp_id_presenca);

-- Q09, Q35: Beneficios e Uso de Beneficio
CREATE INDEX idx_p3_ben_inst_tp
    ON eventos.tbl_beneficio_institucional (ce_instituicao, cp_id_beneficio, tp_beneficio);
CREATE INDEX idx_p3_uso_ben_ins_vl
    ON eventos.tbl_uso_beneficio (ce_beneficio, cp_id_uso_beneficio, ce_inscricao, vl_desconto_aplicado);

-- Q10: Historico de status e usuarios admin
CREATE INDEX idx_p3_hist_st_usr_ins
    ON eventos.tbl_historico_status_inscricao (status_novo, ce_usuario_responsavel, ce_inscricao, cp_id_historico);
CREATE INDEX idx_p3_usr_perf_at_cob
    ON eventos.tbl_usuario_admin (tp_perfil, ind_ativo, cp_id_usuario, nm_login);

-- Q31, Q34, Q37, Q38, Q39, Q40: Cancelamento, Espera, Categoria, Patrocinio, Avaliacao, Associacao
CREATE INDEX idx_p3_canc_ins
    ON eventos.tbl_cancelamento (ce_inscricao);
CREATE INDEX idx_p3_esp_st_at
    ON eventos.tbl_lista_espera (status_espera, ce_atividade);
CREATE INDEX idx_p3_cat_comp_id_nm
    ON eventos.tbl_categoria_inscricao (ind_exige_comprovacao, cp_id_categoria, nm_categoria);
CREATE INDEX idx_p3_pat_cota_ed_vl
    ON eventos.tbl_patrocinio (tp_cota, ce_edicao, ce_instituicao, vl_patrocinio, cp_id_patrocinio);
CREATE INDEX idx_p3_aval_nota_ia
    ON eventos.tbl_avaliacao_atividade (nr_nota, ce_inscricao_atividade, cp_id_avaliacao);
CREATE INDEX idx_p3_assoc_pes_fim
    ON eventos.tbl_associacao_sbtc (ce_pessoa, dt_fim_vigencia);
