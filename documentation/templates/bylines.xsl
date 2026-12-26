<?xml version="1.0" encoding="utf-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  A name on a title page introduces no content, so it is not a heading, yet
  xslTNG sets it as an h3. This module takes the title page layouts of xslTNG
  and turns those headings into paragraphs, for book.xsl and article.xsl to add
  to their templates. The stylesheets for books and articles style them.
-->
<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:db="http://docbook.org/ns/docbook"
    xmlns:h="http://www.w3.org/1999/xhtml"
    xmlns:tmp="http://docbook.org/ns/docbook/templates"
    xmlns="http://www.w3.org/1999/xhtml"
    exclude-result-prefixes="db h tmp"
    version="3.0">
  <xsl:mode name="bylines" on-no-match="shallow-copy"/>

  <xsl:variable name="byline-templates" as="element()+">
    <xsl:apply-templates mode="bylines"
        select="doc('../tools/docbook/5.1/xsltng/2.5.0/xslt/modules/templates.xml')
                /tmp:templates/(db:book | db:article)[.//h:h3]"/>
  </xsl:variable>

  <xsl:template match="h:div[@class = ('author', 'editor')]/h:h3" mode="bylines">
    <p class="byline">
      <xsl:apply-templates select="@*, node()" mode="#current"/>
    </p>
  </xsl:template>
</xsl:stylesheet>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-26

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.6

  ### Added

  - Started the title page bylines shared by books and articles.
-->
