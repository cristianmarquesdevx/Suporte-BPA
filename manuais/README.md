# Manuais técnicos SEMUSA — template A4

Sistema reutilizável de diagramação e geração de PDF para os manuais técnicos
da Secretaria Municipal de Saúde de Porto Velho (SEMUSA), incluindo a série
BPA, SIA/SUS e Firebird.

O modelo entrega uma página física A4 por `<article class="page">`, com capa,
ficha técnica, sumário, seções numeradas, passos, caixas de aviso/atenção/dica,
tabelas, checklist e rodapé paginado. Todo o texto é vetorial e selecionável;
a logo é a única imagem raster do documento.

## Estrutura

```text
manuais/
├── README.md
├── scripts/
│   └── gerar-pdf.ps1          # gera PDF com Microsoft Edge headless
└── template/
    ├── manual.css             # motor de layout A4 reutilizável
    ├── exemplo-manual.html    # exemplo completo com 5 páginas
    └── exemplo-manual.pdf     # PDF real gerado a partir do exemplo
```

A logo usada no cabeçalho e na capa é `logo_prefeitura.png`, na raiz do
repositório. O HTML do exemplo referencia `../../logo_prefeitura.png`.

## Pré-requisitos

- Windows 10 ou 11.
- Microsoft Edge instalado. O script procura nas pastas padrão, no registro do
  Windows e no `PATH`; também aceita `-EdgePath`.
- PowerShell 5.1 ou superior.
- Nenhuma dependência de internet, Python, Node.js, fontes web ou instalação de
  pacotes. A tipografia usa Segoe UI e fontes do sistema.

## Como gerar o PDF de exemplo

Na raiz do repositório:

```powershell
powershell -ExecutionPolicy Bypass -File .\manuais\scripts\gerar-pdf.ps1 `
  -HtmlEntrada .\manuais\template\exemplo-manual.html `
  -PdfSaida .\manuais\template\exemplo-manual.pdf
```

Se a política de execução do Windows estiver restritiva:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\manuais\scripts\gerar-pdf.ps1 `
  -HtmlEntrada "C:\CRISTIAN MARQUES\Suporte-BPA\manuais\template\exemplo-manual.html" `
  -PdfSaida "C:\CRISTIAN MARQUES\Suporte-BPA\manuais\template\exemplo-manual.pdf"
```

Opções úteis:

```powershell
# Abrir o PDF ao final
.\manuais\scripts\gerar-pdf.ps1 `
  -HtmlEntrada .\manuais\template\exemplo-manual.html `
  -PdfSaida .\manuais\template\exemplo-manual.pdf -Abrir

# Informar o Edge explicitamente
.\manuais\scripts\gerar-pdf.ps1 `
  -HtmlEntrada .\manuais\template\exemplo-manual.html `
  -PdfSaida .\manuais\template\exemplo-manual.pdf `
  -EdgePath "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
```

O script:

1. Valida a existência e a extensão do HTML de entrada.
2. Localiza o `msedge.exe` e valida o caminho.
3. Cria o diretório de saída, se necessário.
4. Gera o PDF em um arquivo temporário com um perfil de Edge exclusivo.
5. Confere o cabeçalho `%PDF-` e o tamanho do arquivo.
6. Só então substitui o PDF de saída. Se o Edge falhar, o PDF antigo é
   preservado e o script lança erro.
7. Remove o perfil e o PDF temporários ao final.

Caminhos com espaços e acentos são suportados, tanto na entrada quanto na
saída. O script retorna um objeto com `HtmlEntrada`, `PdfSaida`,
`TamanhoBytes`, `Paginas`, `Edge` e `CodigoSaida`.

## Como criar um manual novo

1. Copie `template/exemplo-manual.html` para a pasta do manual, por exemplo
   `manuais/bpa/manual-bpa.html`.
2. Ajuste o caminho do CSS e da logo no `<head>` e no `<body>`, conforme a
   profundidade da pasta. Em `manuais/bpa/`, o CSS fica
   `../template/manual.css` e a logo `../../logo_prefeitura.png`.
3. Substitua os dados da capa, da ficha técnica, do sumário, dos rodapés e da
   tabela de revisões.
4. Substitua o conteúdo das seções mantendo a estrutura semântica:
   `<h2>` para seções, `<h3>` para subseções, `<table>` com `<caption>` e
   `<th scope="col">`, `<ol class="steps">` para passos e `<ul class="checklist">`
   para verificações.
5. Se acrescentar ou remover páginas, atualize **todos** os rodapés
   (`Página X de N`), o campo "Páginas" da capa e os números do sumário.
6. Gere o PDF com `gerar-pdf.ps1` e abra o arquivo para conferir a paginação.

O exemplo é um documento-modelo: o conteúdo técnico definitivo deve ser
validado pela equipe responsável antes da publicação.

## Estrutura de uma página

Cada página física é um artigo independente:

```html
<article class="page" data-page="2" aria-labelledby="titulo-ficha">
  <header class="page-header">
    <div class="page-header__brand">
      <img class="page-header__logo" src="../../logo_prefeitura.png"
           alt="Logo da Prefeitura de Porto Velho">
      <div class="page-header__org">
        <strong>SEMUSA</strong>
        <span>Secretaria Municipal de Saúde</span>
      </div>
    </div>
    <div class="page-header__doc">
      <strong>Manual Técnico — Modelo A4</strong>
      <span>Ficha técnica e sumário</span>
    </div>
  </header>

  <div class="page-main">
    <!-- conteúdo da página -->
  </div>

  <footer class="page-footer">
    <span class="page-footer__code">MAN-SEMUSA-EX-001 • v1.0</span>
    <span>Uso interno</span>
    <span class="page-footer__page">Página 2 de 5</span>
  </footer>
</article>
```

Regras do motor:

- `@page { size: 210mm 297mm; margin: 0; }` fixa o papel A4.
- `.page` tem `height: calc(297mm - 0.5px)` e `overflow: hidden`. O epsilon de
  0,5 px evita a página fantasma causada pelo arredondamento subpixel do
  LayoutNG do Chromium.
- `page-break-after: always` é aplicado a todas as páginas, exceto a última.
- O rodapé é empurrado para o pé com `margin-top: auto` no contexto flex.
- A paginação é explícita no HTML. O Chromium não implementa caixas de margem
  `@page` com `counter(page)` de forma confiável, por isso não use contadores
  automáticos para o número da página.

> **Atenção:** `overflow: hidden` impede páginas fantasmas, mas também recorta
> conteúdo que ultrapasse a área segura. Sempre gere o PDF e confira
> visualmente cada página depois de editar o conteúdo.

## Componentes disponíveis

| Classe | Uso |
| --- | --- |
| `.page` | Página física A4. Uma por artigo. |
| `.page--cover` | Capa em página inteira, sem padding padrão. |
| `.page-header` / `.page-footer` | Cabeçalho e rodapé das páginas internas. |
| `.page-title` | Título de página sem numeração (ficha, sumário). |
| `.section-title` / `.section-title__number` | Seção numerada com régua azul. |
| `.subsection-title` | Subseção com marcador verde. |
| `.lead` | Parágrafo de abertura. |
| `.table` / `.table--meta` / `.table--form` | Tabelas acessíveis e tabela de formulário. |
| `.callout` | Caixa base de informação. |
| `.callout--warning` | Aviso (âmbar). |
| `.callout--danger` | Atenção (vermelho). |
| `.callout--tip` | Dica (verde). |
| `.callout--info` | Informação (azul). |
| `.callout--compact` / `.callout-grid` | Três caixas compactas lado a lado. |
| `.steps` / `.steps--roomy` | Lista ordenada com marcadores circulares. |
| `.checklist` / `.check-box` | Checklist impresso em duas colunas. |
| `.toc` | Sumário com linhas pontilhadas e número de página. |
| `.support-card` | Cartão de contato/suporte. |
| `.badge` / `.badge--green` | Selo institucional. |
| `.cover__*` | Blocos da capa. |

## Substituir a logo

A logo oficial está em `logo_prefeitura.png` na raiz do repositório. Para
trocar:

1. Substitua o arquivo mantendo o nome, ou atualize todos os atributos `src`
   que apontam para ele.
2. Preserve a proporção original (2799 × 1167 px, aproximadamente 2,4:1).
   No cabeçalho ela é exibida com 9 mm de altura; na capa, com 15 mm.
3. Prefira PNG com fundo branco ou transparente. Não estique a imagem.
4. Teste abrindo o HTML no Edge antes de gerar o PDF.

Se o HTML for movido para outra pasta, ajuste o caminho relativo da logo. O
script aceita caminhos com espaços e acentos, mas o navegador precisa conseguir
resolver o `src` da imagem.

## Campos que devem ser substituídos

- **Capa:** título, subtítulo, código, versão, data, quantidade de páginas e
  texto de apresentação.
- **Ficha técnica:** documento, código, versão, emissão, órgão, unidade
  técnica, público-alvo, classificação, contato, elaboração e aprovação.
- **Sumário:** títulos das seções e números de página.
- **Rodapés:** código, versão e `Página X de N`.
- **Conteúdo:** seções, tabelas, passos, avisos e checklist.
- **Revisões:** versão, data, alteração e responsável.
- **Placeholders:** `[Preencher...]`, `A definir` e `Sistema de Exemplo`.

## Validação realizada neste exemplo

O PDF de exemplo foi gerado com Microsoft Edge headless e auditado com a API
de PDF do Windows e leitura binária do arquivo:

- **5 páginas físicas**, sem página em branco no final.
- **A4:** MediaBox `594,96 × 841,92 pt` (aproximadamente `209,9 × 297,0 mm`).
- **Texto vetorial:** 4 fontes Segoe UI embutidas, 5 mapas `/ToUnicode` e
  4.306 operadores de exibição de texto (`Tj`/`TJ`) nos fluxos descomprimidos.
- **Estrutura marcada:** `/StructTreeRoot` e `/MarkInfo` presentes. Isso não
  equivale a certificação PDF/UA; para uma afirmação formal, valide com
  ferramenta dedicada.
- **Imagens:** apenas 2 objetos de imagem, ambos a logo 2799 × 1167 px
  (capa e cabeçalho). Não há página rasterizada.
- **Screenshots:** todas as 5 páginas foram renderizadas em desktop e no PDF,
  sem overflow, conteúdo cortado ou páginas fantasmas.
- **Caminhos:** teste com pastas e arquivos contendo espaços e acentos
  (`Validação Acentuada`, `Manual BPA ção e acentuação.pdf`) concluído.
- **Falha:** HTML inexistente retorna erro e não cria PDF de saída.

## Limitações

- O Edge via `--print-to-pdf` não expõe todas as opções do CDP/Playwright.
  O PDF é gerado com estrutura marcada, mas **não** é declarado PDF/UA-1 nem
  PDF/A-2b. Para conformidade formal, use um pós-processamento e um validador
  dedicado (por exemplo, veraPDF e um fluxo de validação PDF/UA).
- A paginação é manual. Se o conteúdo crescer, divida-o em outra `.page` e
  atualize rodapés, capa e sumário. Não há repaginação automática.
- A logo é uma imagem PNG raster. Todo o restante (texto, réguas, tabelas,
  ícones tipográficos) é vetorial. Para 100% de vetorização, seria necessário
  substituir a logo por um SVG oficial.
- As fontes são do sistema. Em máquinas sem Segoe UI, o fallback pode alterar
  métricas e quebrar linhas. O alvo é Windows 10/11 com Edge.
- Não use `filter`, `backdrop-filter`, `blur`, `box-shadow` com desfoque ou
  transformações 3D no conteúdo de impressão: esses efeitos podem levar o Skia
  a rasterizar a página. Use bordas, fundos sólidos e sombras de deslocamento
  sem desfoque.
- Variáveis CSS não funcionam dentro de `@page` no Chromium. Mantenha
  `size: 210mm 297mm` literal.
- Evite imagens externas, fontes web e qualquer dependência de rede. O gerador
  funciona offline.
- O PDF não inclui um sumário navegável (outline/bookmarks) próprio; os links
  do sumário são âncoras HTML e podem funcionar no visualizador, mas não
  substituem um outline de PDF.

## Solução de problemas

| Sintoma | Verificação |
| --- | --- |
| Edge não encontrado | Informe `-EdgePath` com o caminho do `msedge.exe`. |
| PDF não gerado | Veja a mensagem do script; confirme o HTML, permissões e a versão do Edge. |
| Conteúdo cortado | Reduza o conteúdo ou crie outra `.page`; confira a área segura. |
| Página em branco no final | Verifique se só existem artigos `.page` no `<body>` e se a última página não tem quebra. |
| Logo não aparece | Confira o caminho relativo e abra o HTML no Edge. |
| Fonte diferente | Instale/atualize o Segoe UI ou use uma máquina Windows de referência. |
| Números do sumário errados | Atualize o sumário e todos os rodapés após inserir/remover páginas. |

## Uso institucional

Documento e identidade visual da Secretaria Municipal de Saúde de Porto Velho
(SEMUSA) / Prefeitura de Porto Velho. A logo pertence à Prefeitura. O template
não contém conteúdo técnico definitivo de instalação; o exemplo é ilustrativo
e deve ser substituído pela equipe responsável por cada sistema.
