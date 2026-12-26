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
    xmlns:tp="http://docbook.org/ns/docbook/templates/private"
    exclude-result-prefixes="db m tp"
    version="3.0">

  <!-- Honour explicit glossary IDs. Terms without an ID use xslTNG's text lookup. -->
  <xsl:template match="db:firstterm[@linkend] | db:glossterm[@linkend]"
                mode="m:link">
    <xsl:param name="content" as="item()*" required="yes"/>
    <xsl:call-template name="tp:link">
      <xsl:with-param name="href" select="''"/>
      <xsl:with-param name="primary-markup" select="false()"/>
      <xsl:with-param name="content" select="$content"/>
    </xsl:call-template>
  </xsl:template>
</xsl:stylesheet>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-26

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Codex: GPT-6

  ### Added

  - Shared the rendering rule for explicit glossary links between articles and books.
-->
