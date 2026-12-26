<?xml version="1.0" encoding="utf-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  Citation rendering shared by the article and book stylesheets, which include
  it with xsl:include so that its templates take precedence over the imported
  DocBook stylesheets.

  A <citation> that wraps one or more <biblioref> elements renders as a single
  bracketed group, with the references separated by semicolons:

    <citation><biblioref linkend="floyd-1967"/><biblioref linkend="hoare-1969"/></citation>
    => [Floyd 1967; Hoare 1969]

  The enclosure and the separator are defined once, below.

  A <biblioref> renders the label of the entry it points to: the abbrev, which
  holds the authors, and the date, which comes from the entry's dates. Both
  language families share it, since the entry decides how its date reads.
-->
<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:db="http://docbook.org/ns/docbook"
    xmlns:f="http://docbook.org/ns/docbook/functions"
    xmlns:m="http://docbook.org/ns/docbook/modes"
    xmlns:pj="urn:papillon-journey:documentation"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns="http://www.w3.org/1999/xhtml"
    exclude-result-prefixes="db f m pj xs"
    version="3.0">
  <xsl:variable name="citation-open" as="xs:string" select="'['"/>
  <xsl:variable name="citation-close" as="xs:string" select="']'"/>
  <xsl:variable name="citation-separator" as="xs:string" select="'; '"/>

  <xsl:template match="db:citation[db:biblioref]" mode="m:docbook">
    <span>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:sequence select="$citation-open"/>
      <xsl:for-each select="db:biblioref">
        <xsl:if test="position() gt 1">
          <xsl:sequence select="$citation-separator"/>
        </xsl:if>
        <xsl:apply-templates select="." mode="m:docbook"/>
      </xsl:for-each>
      <xsl:sequence select="$citation-close"/>
    </span>
  </xsl:template>

  <!-- In the attribution of an epigraph, a citation prints the source as it is
       written in Chinese or Japanese: the author, then the title between the
       marks of the language, with no brackets and no date. The title is the
       link to the entry. A work with no author has its title as its abbrev,
       so the author is left out, and a part is named after what holds it, as
       in 白居易《白氏文集》〈畫彌勒上生幀記〉. The Schematron rules require one
       reference, to an entry in the cjk style. -->
  <xsl:template match="db:citation[parent::db:attribution][db:biblioref]" mode="m:docbook" priority="2">
    <xsl:variable name="ref" select="db:biblioref[1]"/>
    <xsl:variable name="entry" select="id($ref/@linkend, .)"/>
    <xsl:variable name="work" select="pj:work($entry)"/>
    <xsl:variable name="container" select="pj:container($entry)[1]"/>
    <xsl:variable name="abbrev" select="normalize-space($entry/db:abbrev)"/>
    <xsl:variable name="title" select="normalize-space($work/db:title)"/>
    <xsl:variable name="part" select="$work/@relation = ('article', 'chapter')"/>
    <span>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:if test="$abbrev != $title">
        <xsl:value-of select="$abbrev"/>
      </xsl:if>
      <a href="{f:href($ref, $entry)}" class="xref xref-biblioentry">
        <xsl:value-of select="
            (if (exists($container))
             then pj:term($entry, 'title', normalize-space($container/db:title)) else ())
            || (if ($part) then pj:term($entry, 'part-title', $title)
                else if (exists($container)) then ''
                else pj:term($entry, 'title', $title))"/>
      </a>
    </span>
  </xsl:template>

  <!-- The markup is the one of the DocBook stylesheets, with our label. -->
  <xsl:template match="db:biblioref[id(@linkend, .)[self::db:biblioentry]]" mode="m:docbook">
    <xsl:variable name="target" select="id(@linkend, .)"/>
    <a href="{f:href(., $target)}" class="xref xref-biblioentry">
      <span class="label"><span class="abbrev"><xsl:value-of select="pj:label($target)"/></span></span>
    </a>
  </xsl:template>
</xsl:stylesheet>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-25

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.5

  ### Added

  - Rendered grouped citations as a single bracketed list of references.
  - Rendered each reference as the author part of its entry and a date.
-->
