@echo off
REM ============================================================================
REM sync-tudo.bat - Sincroniza conteudo de v3-indigo-dourado para as 3 branches
REM Projeto: Célia Lima (celialima-psicoterapia)
REM
REM Este script faz a sincronizacao EM SEQUENCIA para as 3 branches destino:
REM   1. main                       (terracota)
REM   2. v3-lilas-dourado           (lilas)
REM   3. v-turquesa-noite-celia     (turquesa)
REM
REM Cada branch recebe o CONTEUDO novo (contato com 2 boxes, sobre, atendimento,
REM artigos, fotos, etc.) mas MANTEM seu TEMA (globals.css, heroes SVG, tailwind).
REM
REM USO:
REM   sync-tudo.bat
REM
REM PRE-REQUISITOS:
REM   - Estar na pasta celialima-sync (clone do repo)
REM   - Ter feito git fetch --all --prune antes
REM   - Nao ter mudancas nao commitadas (o script aborta se houver)
REM ============================================================================

setlocal enabledelayedexpansion

set "FONTE=v3-indigo-dourado"
set "REMOTE=origin"

echo.
echo ============================================================
echo   SYNC TUDO - Sincronizando 3 branches a partir de %FONTE%
echo ============================================================
echo.

REM ---------- checar mudancas nao commitadas ----------
git diff-index --quiet HEAD --
if %errorlevel% neq 0 (
  echo [X] Existem mudancas nao commitadas. Rodando git stash...
  git stash --include-untracked
)

REM ---------- atualizar refs do remote ----------
echo [..] Buscando branches do remote...
git fetch %REMOTE% --prune
if %errorlevel% neq 0 (
  echo [X] Erro ao buscar branches do remote.
  goto :fim_erro
)

REM ---------- validar que a fonte existe ----------
git rev-parse --verify "%REMOTE%/%FONTE%" >nul 2>&1
if %errorlevel% neq 0 (
  echo [X] Branch fonte nao encontrada: %FONTE%
  echo     Branches disponiveis:
  git branch -a
  goto :fim_erro
)

REM ---------- Lista de branches destino ----------
set "DESTINOS[1]=main"
set "DESTINOS[2]=v3-lilas-dourado"
set "DESTINOS[3]=v-turquesa-noite-celia"

REM ---------- Sincronizar cada destino ----------
for /L %%i in (1,1,3) do (
  call :sync_branch %%i
  if !errorlevel! neq 0 (
    echo.
    echo [X] Erro ao sincronizar destino %%i. Abortando.
    goto :fim_erro
  )
)

echo.
echo ============================================================
echo   [OK] Sincronizacao concluida para as 3 branches!
echo ============================================================
echo.
echo Vercel vai redeployar automaticamente (~2-3 min cada^).
echo.
echo Links para verificacao:
echo   Terracota: https://celialima-psicoterapia-git-main-seuprojeto.vercel.app/contato
echo   Lilas:     https://celialima-psicoterapia-git-v3-lilas-dourado-seuprojeto.vercel.app/contato
echo   Turquesa:  https://celialima-psicoterapia-cw1u-f6gdejgsj-seuprojeto.vercel.app/contato
echo   Indigo:    https://celialima-psicoterapia-f91fvgryq-seuprojeto.vercel.app/contato
echo.
echo Confirme em cada um:
echo   - 2 boxes lado a lado
echo   - Box email: celialima.terapeuta@gmail.com + botao "Enviar mensagem por email"
echo   - Box WhatsApp: +55 11 97408-0178 + botao "Fale comigo"
echo.
goto :fim_ok

REM ============================================================================
REM FUNCAO: Sincronizar uma branch destino
REM ============================================================================
:sync_branch
set "IDX=%~1"
call set "DESTINO=%%DESTINOS[%IDX%]%%"

echo.
echo ============================================================
echo   [%IDX%/3] Sincronizando: %FONTE% -^> %DESTINO%
echo ============================================================

REM ---------- trocar pro destino ----------
echo [--] Trocando para %DESTINO%...
git checkout %DESTINO%
if %errorlevel% neq 0 (
  echo [X] Branch nao encontrada: %DESTINO%
  exit /b 1
)

git pull %REMOTE% %DESTINO% --ff-only
if %errorlevel% neq 0 (
  echo [X] Erro ao fazer pull do %DESTINO%.
  echo     Tente resolver manualmente com: git reset --hard origin/%DESTINO%
  exit /b 1
)

REM ---------- trazer arquivos de CONTEUDO da fonte ----------
echo [--] Trazendo arquivos de conteudo de %FONTE%...

call :trazer_arquivo "src/app/page.tsx"
call :trazer_arquivo "src/app/sobre/page.tsx"
call :trazer_arquivo "src/app/contato/page.tsx"
call :trazer_arquivo "src/app/atendimento/page.tsx"
call :trazer_arquivo "src/app/livro/page.tsx"
call :trazer_arquivo "src/app/caixa-de-ferramentas/page.tsx"
call :trazer_arquivo "src/app/caixa-de-ferramentas/[slug]/page.tsx"
call :trazer_arquivo "src/app/saude-mental/page.tsx"
call :trazer_arquivo "src/app/saude-mental/[slug]/page.tsx"
call :trazer_arquivo "src/app/contextos/[slug]/page.tsx"

call :trazer_arquivo "src/data/articles.json"
call :trazer_arquivo "src/lib/articles.ts"

call :trazer_arquivo "src/components/site-header.tsx"
call :trazer_arquivo "src/components/site-footer.tsx"
call :trazer_arquivo "src/components/article-card.tsx"
call :trazer_arquivo "src/components/page-hero.tsx"

call :trazer_diretorio "public/contextos"
call :trazer_diretorio "public/artigos"

REM ---------- ARQUIVOS DE TEMA - NAO TOCAR ----------
echo [II] Tema preservado: globals.css, hero-fundo.svg, hero-paginas.svg, tailwind.config.ts

REM ---------- conferir mudancas ----------
echo [--] Conferindo mudancas:
git status -s

REM ---------- confirmar ----------
echo.
set /p "resp=> Confirmar commit e push para %DESTINO%? [s/N]: "
if /i not "%resp%"=="s" (
  echo [II] Abortado para %DESTINO%. Mudancas ficam no working tree.
  echo     Para descartar: git checkout -- .
  exit /b 1
)

REM ---------- commit + push ----------
git add -A
git reset HEAD -- sync-tudo.bat sync-conteudo.bat sync-conteudo-v2.bat 2>nul

git commit -m "sync: conteudo atualizado de %FONTE% (contato com 2 boxes, sobre, atendimento, artigos, fotos). Tema preservado."

if %errorlevel% neq 0 (
  echo [X] Erro ao commitar.
  exit /b 1
)

echo [--] Push para %REMOTE%/%DESTINO%...
git push %REMOTE% %DESTINO%
if %errorlevel% neq 0 (
  echo [X] Erro ao fazer push. Verifique autenticacao.
  exit /b 1
)

echo [OK] %DESTINO% sincronizado com sucesso.
exit /b 0

REM ============================================================================
REM FUNCOES AUXILIARES
REM ============================================================================

:trazer_arquivo
git cat-file -e "origin/%FONTE%:%~1" 2>nul
if %errorlevel% equ 0 (
  git checkout "origin/%FONTE%" -- "%~1" 2>nul
  if %errorlevel% equ 0 (
    echo   [OK] %~1
  ) else (
    echo   [!!] %~1 (erro ao trazer^)
  )
) else (
  echo   [--] %~1 (nao existe na fonte - pulando^)
)
goto :eof

:trazer_diretorio
git ls-tree -r --name-only "origin/%FONTE%" -- "%~1" 2>nul | findstr . >nul
if %errorlevel% equ 0 (
  git checkout "origin/%FONTE%" -- "%~1" 2>nul
  if %errorlevel% equ 0 (
    for /f %%A in ('git ls-tree -r --name-only "origin/%FONTE%" -- "%~1" 2^>nul ^| find /c /v ""') do set count=%%A
    echo   [OK] %~1\ (!count! arquivos^)
  ) else (
    echo   [!!] %~1\ (erro ao trazer^)
  )
) else (
  echo   [--] %~1\ (nao existe na fonte - pulando^)
)
goto :eof

:fim_erro
endlocal
exit /b 1

:fim_ok
endlocal
exit /b 0
