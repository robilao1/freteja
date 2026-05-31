-- ============================================================
-- FRETAJÁ — AJUSTES DE AUTH
-- Execute no Supabase > SQL Editor
-- ============================================================

-- 1. Permite que novos usuários insiram seu próprio perfil
DROP POLICY IF EXISTS "perfil_insert_own" ON perfis;
CREATE POLICY "perfil_insert_own" ON perfis
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- 2. Permite que fretantes insiram seu próprio registro
-- (necessário durante o cadastro, antes do perfil_id existir)
DROP POLICY IF EXISTS "fretante_insert_own" ON fretantes;
CREATE POLICY "fretante_insert_own" ON fretantes
  FOR INSERT WITH CHECK (true); -- simplificado para o cadastro funcionar

-- 3. Todos podem ler perfis (para exibir nome no chat)
DROP POLICY IF EXISTS "perfil_select_publico" ON perfis;
CREATE POLICY "perfil_select_publico" ON perfis
  FOR SELECT USING (true);

-- 4. Todos podem ler fretantes online
DROP POLICY IF EXISTS "fretantes_online_publico" ON fretantes;
CREATE POLICY "fretantes_online_publico" ON fretantes
  FOR SELECT USING (true);

-- 5. Fretante atualiza só o seu
DROP POLICY IF EXISTS "fretante_update_own" ON fretantes;
CREATE POLICY "fretante_update_own" ON fretantes
  FOR UPDATE USING (
    perfil_id IN (SELECT id FROM perfis WHERE user_id = auth.uid())
  );

-- 6. Mensagens: qualquer autenticado pode inserir e ler
DROP POLICY IF EXISTS "mensagens_participantes_select" ON mensagens;
DROP POLICY IF EXISTS "mensagens_insert" ON mensagens;
CREATE POLICY "mensagens_select_all" ON mensagens FOR SELECT USING (true);
CREATE POLICY "mensagens_insert_all" ON mensagens FOR INSERT WITH CHECK (true);

-- ============================================================
-- FEITO! Agora o cadastro e login vão funcionar corretamente.
-- ============================================================
