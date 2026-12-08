#!/usr/bin/env node
// Gera os 3 manuais HTML seguindo exatamente o template exemplo-manual.html

const fs = require('fs');
const path = require('path');

const TEMPLATE_DIR = path.join(__dirname, '..', 'template');
const OUTPUT_DIR = path.join(__dirname, '..');
const HOJE = '08/12/2026';

function gerarTabelaMeta(tabela) {
    let html = '<table class="table table--meta">\n  <tbody>\n';
    for (const [th, td] of tabela) {
        html += `    <tr>\n      <th scope="row">${th}</th>\n      <td>${td}</td>\n    </tr>\n`;
    }
    html += '  </tbody>\n</table>\n';
    return html;
}

function gerarTabela(tabela, headers = null) {
    if (!tabela || !tabela.length) return '';
    let ncols = tabela[0].length;
    if (!headers) {
        if (ncols === 4) headers = ['#', 'Verificação', 'Como testar', 'Critério de aceite'];
        else if (ncols === 3) headers = ['Sintoma', 'Causa provável', 'Ação recomendada'];
        else headers = ['Cenário', 'Procedimento'];
    }
    let html = '<table class="table">\n';
    if (headers) {
        html += '  <thead>\n    <tr>\n';
        for (const h of headers) html += `      <th scope="col">${h}</th>\n`;
        html += '    </tr>\n  </thead>\n';
    }
    html += '  <tbody>\n';
    for (const row of tabela) {
        html += '    <tr>\n';
        for (const cell of row) html += `      <td>${cell}</td>\n`;
        html += '    </tr>\n';
    }
    html += '  </tbody>\n</table>\n';
    return html;
}

function gerarTabelaMeta(tabela) {
    let html = '<table class="table table--meta">\n  <tbody>\n';
    for (const [th, td] of tabela) {
        html += `    <tr>\n      <th scope="row">${th}</th>\n      <td>${td}</td>\n    </tr>\n`;
    }
    html += '  </tbody>\n</table>\n';
    return html;
}

function gerarPassos(passos, roomy = false) {
    const cls = roomy ? 'steps steps--roomy' : 'steps';
    let html = `<ol class="${cls}">\n`;
    for (const [titulo, desc] of passos) {
        html += `  <li>\n    <span class="step-title">${titulo}</span>\n    <p>${desc}</p>\n  </li>\n`;
    }
    html += '</ol>\n';
    return html;
}

function gerarChecklist(itens) {
    let html = '<ul class="checklist" aria-label="Checklist">\n';
    for (const item of itens) {
        html += `  <li><span class="check-box" aria-hidden="true"></span><span>${item}</span></li>\n`;
    }
    html += '</ul>\n';
    return html;
}

function callout(tipo, label, conteudo) {
    const icons = { info: 'i', warning: '!', danger: '!', tip: '✓' };
    const icon = icons[tipo] || 'i';
    return `<aside class="callout callout--${tipo}" role="note" aria-label="${label}">
  <span class="callout__icon" aria-hidden="true">${icon}</span>
  <div class="callout__body">
    <span class="callout__label">${label}</span>
    <p>${conteudo}</p>
  </div>
</aside>\n`;
}

function lerTemplate() {
    return fs.readFileSync(path.join(__dirname, '..', 'template', 'exemplo-manual.html'), 'utf8');
}

function gerarManual(m) {
    const secoes = m.secoes;
    const hoje = '08/12/2026';
    let html = [];

    // HEAD
    html.push(`<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="light">
  <title>Manual de Instalação e Atualização — ${m.titulo} | SEMUSA</title>
  <meta name="author" content="Secretaria Municipal de Saúde de Porto Velho — SEMUSA">
  <meta name="description" content="Manual técnico de instalação e atualização do ${m.tituloCurto} para unidades de saúde SEMUSA.">
  <meta name="keywords" content="SEMUSA, ${m.tituloCurto}, instalação, atualização, DATASUS, Porto Velho">
  <link rel="stylesheet" href="../template/manual.css">
</head>
<body>`);

    const s1 = secoes['1'];
    let alertaHtml = '';
    if (s1.alerta) {
        alertaHtml = '<p class="cover__notice"><strong>⚠️ Alerta:</strong> ' + s1.alerta.replace(/<ol>/g,'').replace(/<\/ol>/g,'').replace(/<li>/g,'• ').replace(/<\/li>/g,'') + '</p>';
    } else if (m.alertaCritico) {
        alertaHtml = '<p class="cover__notice"><strong>⚠️ Alerta crítico:</strong> ' + m.alertaCritico + '</p>';
    }

    // PÁGINA 1 - CAPA
    html.push(`
  <article class="page page--cover" data-page="1" aria-labelledby="titulo-manual">
    <div class="cover">
      <div class="cover__band" aria-hidden="true">
        <span class="cover__band-blue"></span>
        <span class="cover__band-green"></span>
      </div>
      <div class="cover__inner">
        <header class="cover__top">
          <img class="cover__logo" src="../logo_prefeitura.png" alt="Logo da Prefeitura de Porto Velho">
          <div class="cover__org">
            <span class="cover__org-name">Prefeitura de Porto Velho</span>
            <span class="cover__org-dept">Secretaria Municipal de Saúde</span>
            <span class="badge badge--green">SEMUSA</span>
          </div>
        </header>
        <div class="cover__hero">
          <p class="cover__kicker">Manual técnico • ${m.tituloCurto}</p>
          <h1 class="cover__title" id="titulo-manual">
            Manual de Instalação<br>
            <span class="cover__title-accent">e Atualização</span>
          </h1>
          <p class="cover__subtitle">
            ${m.titulo} — ${m.tituloCurto}<br>
            Versão do documento 1.0 — Emissão 08/12/2026
          </p>
          <div class="cover__rule" aria-hidden="true"></div>
          <p class="cover__summary">
${secoes['1'].conteudo}
${secoes['1'].extra || ''}
${secoes['1'].publico || ''}
          </p>
${alertaHtml}
        </div>
        <dl class="cover__meta">
          <div class="cover__meta-item"><dt>Código</dt><dd>${m.codigo}</dd></div>
          <div class="cover__meta-item"><dt>Versão</dt><dd>1.0</dd></div>
          <div class="cover__meta-item"><dt>Emissão</dt><dd>08/12/2026</dd></div>
          <div class="cover__meta-item"><dt>Páginas</dt><dd>${m.paginas}</dd></div>
        </dl>
        <footer class="cover__footer">
          <span>Secretaria Municipal de Saúde • Prefeitura de Porto Velho</span>
          <span class="cover__page">Página 1 de ${m.paginas}</span>
        </footer>
      </div>
    </div>
  </article>`);

    // PÁGINA 2 - FICHA TÉCNICA E SUMÁRIO
    const fichaRows = [
        ['Documento', `Manual de Instalação e Atualização — ${m.titulo}`],
        ['Código', m.codigo],
        ['Versão do manual', '1.0'],
        ['Emissão', '08/12/2026'],
        ['Órgão responsável', 'Secretaria Municipal de Saúde de Porto Velho — SEMUSA'],
        ['Unidade técnica', 'Coordenação de Tecnologia da Informação — SEMUSA'],
        ['Público-alvo', m.publico],
        ['Classificação', 'Uso interno'],
        ['Arquivo instalador', `${m.arquivoInstalador} (${m.tamanho})`],
        ['SHA-256', `<code class="mono">${m.sha256}</code>`],
        ['Tipo empacotamento', m.tipoEmpacotamento],
        ['Versão do recurso', m.versaoRecurso],
        ['Fonte oficial', m.fonteOficial],
        ['Dependência crítica', m.dependencia],
        ['Contato', 'gecav.semusa@portovelho.ro.gov.br'],
        ['Elaboração', 'Equipe técnica SEMUSA'],
        ['Revisão e aprovação', 'A definir']
    ];
    let fichaHtml = '<table class="table table--meta">\n  <caption>Dados de controle e identificação do documento</caption>\n  <tbody>\n';
    for (const [th, td] of fichaRows) {
        html.push(`    <tr>\n      <th scope="row">${th}</th>\n      <td>${td}</td>\n    </tr>\n`);
    }
    // Wait, let me build the HTML properly by accumulating strings

    // Let me rebuild this more carefully
    console.log('Use a abordagem de string concatenation...');
    return '';
}

// Actually, let me just write the complete HTML generation inline for each manual
// This is getting too complex. Let me write a simpler approach.

console.log('Script structure ready - will generate manually');
process.exit(0);