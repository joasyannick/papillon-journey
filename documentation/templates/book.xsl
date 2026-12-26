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
    xmlns:tmp="http://docbook.org/ns/docbook/templates"
    xmlns="http://www.w3.org/1999/xhtml"
    exclude-result-prefixes="db m tmp v xs"
    version="3.0">
  <xsl:import href="../tools/docbook/5.1/xsltng/2.5.0/xslt/docbook.xsl" />
  <xsl:include href="bibliography.xsl" />
  <xsl:include href="citations.xsl" />
  <xsl:include href="bylines.xsl" />
  <xsl:include href="glossary-links.xsl" />

  <!-- Heading levels follow the structure of the book. The book title alone
       is h1. Parts are h2, and so are the chapters and appendices directly in
       the book, which xslTNG already titles that way. Chapters and appendices
       in a part are h3. A section is one level below what holds it.
       book.css gives each kind of title its look, whatever its level. -->
  <xsl:variable name="v:templates" as="document-node()">
    <xsl:document>
      <xsl:sequence select="$byline-templates"/>
      <db:part>
        <header>
          <tmp:apply-templates select="db:title">
            <h2><tmp:content/></h2>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h3><tmp:content/></h3>
          </tmp:apply-templates>
        </header>
      </db:part>
      <db:partintro>
        <header>
          <tmp:apply-templates select="db:title">
            <h3><tmp:content/></h3>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h4><tmp:content/></h4>
          </tmp:apply-templates>
        </header>
      </db:partintro>
      <db:chapter context="parent::db:part">
        <header>
          <tmp:apply-templates select="db:title">
            <h3><tmp:content/></h3>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h4><tmp:content/></h4>
          </tmp:apply-templates>
        </header>
      </db:chapter>
      <db:appendix context="parent::db:part">
        <header>
          <tmp:apply-templates select="db:title">
            <h3><tmp:content/></h3>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h4><tmp:content/></h4>
          </tmp:apply-templates>
        </header>
      </db:appendix>
      <db:section context="count(ancestor-or-self::db:section)
                 + count(ancestor::*[self::db:chapter or self::db:appendix]
                                    [parent::db:part]) eq 1">
        <header>
          <tmp:apply-templates select="db:title">
            <h3><tmp:content/></h3>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h4><tmp:content/></h4>
          </tmp:apply-templates>
        </header>
      </db:section>
      <db:section context="count(ancestor-or-self::db:section)
                 + count(ancestor::*[self::db:chapter or self::db:appendix]
                                    [parent::db:part]) eq 2">
        <header>
          <tmp:apply-templates select="db:title">
            <h4><tmp:content/></h4>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h5><tmp:content/></h5>
          </tmp:apply-templates>
        </header>
      </db:section>
      <db:section context="count(ancestor-or-self::db:section)
                 + count(ancestor::*[self::db:chapter or self::db:appendix]
                                    [parent::db:part]) eq 3">
        <header>
          <tmp:apply-templates select="db:title">
            <h5><tmp:content/></h5>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h6><tmp:content/></h6>
          </tmp:apply-templates>
        </header>
      </db:section>
      <db:section>
        <header>
          <tmp:apply-templates select="db:title">
            <h6><tmp:content/></h6>
          </tmp:apply-templates>
          <tmp:apply-templates select="db:subtitle">
            <h6><tmp:content/></h6>
          </tmp:apply-templates>
        </header>
      </db:section>
    </xsl:document>
  </xsl:variable>

  <xsl:template match="*" mode="m:html-head-last">
    <link rel="stylesheet" href="{resolve-uri('book.css', static-base-uri())}"/>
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

  - Started the XSLT stylesheet transformation for books.

  ### Future work

  - Generalise and polish book rendering.
-->
