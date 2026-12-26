<?xml version="1.0" encoding="utf-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:db="http://docbook.org/ns/docbook"
    xmlns:m="http://docbook.org/ns/docbook/modes"
    xmlns:v="http://docbook.org/ns/docbook/variables"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns="http://www.w3.org/1999/xhtml"
    exclude-result-prefixes="db m v xs"
    version="3.0">
  <xsl:import href="../tools/docbook/5.1/xsltng/2.5.0/xslt/docbook.xsl" />
  <xsl:include href="bibliography.xsl" />
  <xsl:include href="citations.xsl" />
  <xsl:include href="bylines.xsl" />
  <xsl:include href="glossary-links.xsl" />

  <xsl:variable name="v:templates" as="document-node()">
    <xsl:document>
      <xsl:sequence select="$byline-templates"/>
    </xsl:document>
  </xsl:variable>

  <xsl:template match="*" mode="m:html-head-last">
    <link rel="stylesheet" href="{resolve-uri('article.css', static-base-uri())}"/>
  </xsl:template>
</xsl:stylesheet>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-26

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.6
  - Codex: GPT-5.6 Sol, GPT-6

  ### Added

  - Started the XSLT stylesheet transformation for articles.

  ### Future work

  - Generalise and polish article rendering.
-->
