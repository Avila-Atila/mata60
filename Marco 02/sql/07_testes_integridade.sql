-- =============================================================================
-- EventOS (Marco 2 - OCRA) - Suite de Verificacao de Integridade Referencial
-- Reproduz os testes da avaliacao do Marco 1 (E10-I1, E10-I2, E10-B1, E10-B2)
-- e valida o fechamento de loops e especializacao disjunta no novo esquema.
-- ATENCAO: Cada comando abaixo DEVE SER BLOQUEADO pelo SGBD (erro esperado).
-- =============================================================================

-- [TESTE 1 - E10-I1 / E10-U1] Loop eliminado em tbl_aceite_termo (3FN):
-- A coluna ce_pessoa foi removida de tbl_aceite_termo; o titular e derivado exclusivamente via ce_inscricao.
-- Qualquer tentativa de inserir aceite sem inscricao valida e bloqueada por NOT NULL / FK.
-- INSERT INTO eventos.tbl_aceite_termo (ce_termo, ce_inscricao, ind_aceito) VALUES (1, NULL, TRUE);

-- [TESTE 2 - E10-I2] Loop fechado em tbl_item_financeiro (ce_inscricao_atividade x ce_inscricao):
-- Tenta lancar item financeiro na inscricao 1 apontando para matricula de atividade da inscricao 2.
-- Deve falhar por violacao de fk_item_insativ (ce_inscricao_atividade, ce_inscricao).
-- INSERT INTO eventos.tbl_item_financeiro (ce_inscricao, tp_item, ds_item, vl_item, ce_inscricao_atividade)
-- SELECT 1, 'ATIVIDADE', 'Teste divergencia E10-I2', 50.00, ia.cp_id_inscricao_atividade
-- FROM eventos.tbl_inscricao_atividade ia WHERE ia.ce_inscricao = 2 FETCH FIRST 1 ROW ONLY;

-- [TESTE 3 - E10-B1] Fechamento de edicao em tbl_inscricao (categoria de outra edicao):
-- Tenta inserir inscricao na edicao 1 com categoria pertencente a edicao 2.
-- Deve falhar por violacao de fk_inscricao_categoria (ce_categoria, ce_edicao).
-- INSERT INTO eventos.tbl_inscricao (ce_pessoa, ce_edicao, ce_categoria, ce_preco, status_inscricao, vl_total_inscricao)
-- SELECT 1, 1, c.cp_id_categoria, p.cp_id_preco, 'INICIADA', 100.00
-- FROM eventos.tbl_categoria_inscricao c
-- JOIN eventos.tbl_preco_inscricao p ON p.ce_categoria = c.cp_id_categoria
-- WHERE c.ce_edicao = 2 FETCH FIRST 1 ROW ONLY;

-- [TESTE 4 - E10-B2] Fechamento de edicao em tbl_certificado (atividade de outra edicao):
-- Tenta emitir certificado da edicao 1 referenciando atividade pertencente a edicao 2.
-- Deve falhar por violacao de fk_certificado_atividade (ce_atividade, ce_edicao).
-- INSERT INTO eventos.tbl_certificado (ce_pessoa, ce_edicao, ce_atividade, tp_certificado, cd_validacao)
-- SELECT 1, 1, a.cp_id_atividade, 'ATIVIDADE', 'TESTE-E10-B2-BLOCK'
-- FROM eventos.tbl_atividade a WHERE a.ce_edicao = 2 FETCH FIRST 1 ROW ONLY;

-- [TESTE 5 - Cancelamento Loop] Fechamento em tbl_cancelamento (ce_inscricao_atividade x ce_inscricao):
-- Tenta cancelar atividade da inscricao 2 usando ce_inscricao = 1.
-- Deve falhar por violacao de fk_cancelamento_insativ (ce_inscricao_atividade, ce_inscricao).
-- INSERT INTO eventos.tbl_cancelamento (ce_inscricao, ce_inscricao_atividade, ds_motivo)
-- SELECT 1, ia.cp_id_inscricao_atividade, 'Teste loop cancelamento'
-- FROM eventos.tbl_inscricao_atividade ia WHERE ia.ce_inscricao = 2 FETCH FIRST 1 ROW ONLY;

-- [TESTE 6 - Especializacao Disjunta] Pagamento BOLETO inserido em tbl_pagamento_cartao:
-- Deve falhar por violacao de fk_pagcartao_pagamento (ce_pagamento, tp_pagamento).
-- INSERT INTO eventos.tbl_pagamento_cartao (ce_pagamento, tp_pagamento, nm_bandeira, nr_final_cartao, nr_parcelas)
-- SELECT p.cp_id_pagamento, 'CARTAO', 'VISA', '1234', 1
-- FROM eventos.tbl_pagamento p WHERE p.tp_pagamento = 'BOLETO' FETCH FIRST 1 ROW ONLY;

-- [TESTE 7 - Integridade Referencial 3FN Pais] Cadastro de pessoa com codigo de pais inexistente ('ZZ'):
-- Deve falhar por violacao de fk_pessoa_pais (pais_pessoa -> eventos.tbl_pais).
-- INSERT INTO eventos.tbl_pessoa (nm_pessoa, cpf_pessoa, email_pessoa, pais_pessoa)
-- VALUES ('Teste Pais Invalido', '99999999999', 'teste.zz@eventos.test', 'ZZ');
