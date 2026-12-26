<?xml version="1.0" encoding="utf-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  Bibliography rendering shared by the article and book stylesheets, which
  include it with xsl:include so that its templates take precedence over the
  imported DocBook stylesheets.

  The language of an entry selects a row of terms.xml, which gives the style
  of the entry and the terms of its language, such as "et al.", "n.d.", and
  "translated by". The language of the source decides, even in an English
  document, and a language without a row stops the transformation. Two styles
  exist.

  The Chicago author-date style opens an entry with the author and the year,
  which are what a citation such as [Hoare 1969] points to. These are the
  deviations from Chicago:

  - Emphasis replaces quotation marks. The title of the cited work is in
    italics, whether it is an article, a chapter, or a book, and the journal
    or book that contains it is in roman. Quotation marks depend on the
    language and italics do not, and a single rule covers every kind of entry.
  - A subtitle is in italics like the title, and a period separates the two
    where the source may print a colon. The period itself is in roman.
  - A list of more than four names stops at three names and "et al.", where
    Chicago allows ten names and then shortens to seven.
  - A project document, cited by its identifier, opens with that identifier
    instead of an author and a year.

  The abbreviation of an entry holds its authors alone, and the label that a
  citation shows is built from it and from the date of the entry, so a
  reference list and its citations never disagree; a project document, which
  is identified by its abbreviation, takes its year from its copyright notice.

  The style of GB/T 7714 is used by Chinese and Japanese entries, with the
  terms of the traditional or the simplified script as the entry declares:
  a letter in square brackets after the title, as in [M], says what kind of
  work it is, since neither language has italics. They deviate from it in two
  ways: the letters are used for Japanese, whose own standard marks titles
  with quotation marks, and a list of authors follows the limits of English.

  The DocBook stylesheets list an <othercredit> (translator, reviewer,
  designer, and so on) among the people of a bibliography entry, but define no
  template for it, which stops the transformation. Both styles print the
  translators, after the title, and drop every other credit until credits are
  designed.
-->
<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:db="http://docbook.org/ns/docbook"
    xmlns:xlink="http://www.w3.org/1999/xlink"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:m="http://docbook.org/ns/docbook/modes"
    xmlns:pj="urn:papillon-journey:documentation"
    xmlns:t="urn:papillon-journey:terms"
    xmlns="http://www.w3.org/1999/xhtml"
    exclude-result-prefixes="db xlink xs m pj t"
    version="3.0">
  <!-- TODO: render the other credits of bibliography entries -->
  <xsl:template match="db:othercredit" mode="m:docbook"/>

  <!-- A reference list entry. -->
  <xsl:template match="db:biblioentry[pj:style(.) = 'western']" mode="m:docbook">
    <p>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:apply-templates select="." mode="pj:reference"/>
    </p>
  </xsl:template>

  <!-- An expanded list shows the full reference of the entry each of its
       wrappers points to. The role of the list is what asks for it. -->
  <xsl:template match="db:bibliolist[@role = 'expanded']/db:bibliomixed[db:biblioref][id(db:biblioref/@linkend, .)[pj:style(.) = 'western']]" mode="m:docbook">
    <p>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:apply-templates select="id(db:biblioref/@linkend, .)" mode="pj:reference"/>
    </p>
  </xsl:template>

  <!-- Entries in the style of GB/T 7714. -->
  <xsl:template match="db:biblioentry[pj:style(.) = 'cjk']" mode="m:docbook">
    <p>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:apply-templates select="." mode="pj:reference-cjk"/>
    </p>
  </xsl:template>

  <xsl:template match="db:bibliolist[@role = 'expanded']/db:bibliomixed[db:biblioref][id(db:biblioref/@linkend, .)[pj:style(.) = 'cjk']]" mode="m:docbook">
    <p>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:apply-templates select="id(db:biblioref/@linkend, .)" mode="pj:reference-cjk"/>
    </p>
  </xsl:template>

  <!-- An entry in a language without a row in terms.xml matches neither
       template above, because the processor treats an error in a pattern as
       a pattern that does not match. Looking the language up again here
       stops the transformation with the message of the lookup, instead of
       letting the stylesheets of DocBook render the entry with the wrong
       terms.

       The priority is deliberate. This template and the two of the styles
       match the same entries, and without it they tie at the default
       priority, so the processor picks one by its place in the file and warns
       of an ambiguous match (XTDE0540). With the higher priority this one
       always runs first, checks the style, and next-match hands the entry to
       the template of its style. Do not remove it, and do not give the
       templates of the styles a priority of 2 or more. -->
  <xsl:template match="db:biblioentry | db:bibliolist[@role = 'expanded']/db:bibliomixed[db:biblioref]" mode="m:docbook" priority="2">
    <xsl:if test="some $entry in (self::db:biblioentry, id(db:biblioref/@linkend, .))
                  satisfies not(pj:style($entry) = ('western', 'cjk'))">
      <xsl:message terminate="yes">The style of an entry is neither western nor cjk.</xsl:message>
    </xsl:if>
    <xsl:next-match/>
  </xsl:template>

  <xsl:template match="db:biblioentry" mode="pj:reference">
    <xsl:variable name="self" select="."/>
    <xsl:variable name="abbrev" select="normalize-space(db:abbrev)"/>
    <!-- Project documents are cited by identifier, not by author and year. -->
    <xsl:variable name="internal" select="pj:project(.)"/>
    <xsl:variable name="work" select="pj:work(.)"/>
    <xsl:variable name="container" select="pj:container(.)"/>
    <xsl:variable name="series" select="pj:groups(.)"/>
    <xsl:variable name="all" select="$work | $container | $series"/>

    <xsl:variable name="authors"
                  select="$work/(db:author | db:authorgroup/db:author | db:orgname)"/>
    <xsl:variable name="year" select="
        if (not($internal)) then pj:date-token(.)
        else ($all/db:copyright/db:year, $all/db:pubdate[normalize-space()])[1]
             ! replace(., '^.*?(\d{4}).*$', '$1')"/>
    <xsl:variable name="editors"
                  select="$work/(db:editor | db:authorgroup/db:editor)"/>
    <xsl:variable name="title" select="$work/db:title"/>
    <xsl:variable name="translators" select="$all/db:othercredit[@class = 'translator']"/>
    <xsl:variable name="pages"
                  select="($all/db:pagenums)[1]"/>
    <xsl:variable name="note"
                  select="$all/db:bibliomisc[not(@role = 'type')][not(db:link)]"/>

    <xsl:variable name="sentences" as="element(pj:s)*">
      <!-- Who and when. -->
      <xsl:if test="$internal">
        <!-- A chapter is identified by its book, and its own title follows the year. -->
        <pj:s>
          <xsl:value-of select="($container/db:biblioid[@class = 'pubsnumber'], $abbrev)[1]"/>
        </pj:s>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="exists($authors)">
          <pj:s><xsl:value-of select="pj:names(., $authors, true())"/></pj:s>
        </xsl:when>
        <xsl:when test="exists($editors)">
          <!-- An edited work is listed under its editors. -->
          <pj:s>
            <xsl:value-of select="pj:names(., $editors, true())
                                  || pj:term(., if (count($editors) gt 1) then 'editors' else 'editor')"/>
          </pj:s>
        </xsl:when>
      </xsl:choose>
      <xsl:if test="$year">
        <pj:s><xsl:value-of select="$year"/></pj:s>
      </xsl:if>

      <!-- The cited work. Italics mark what stands alone or holds other works,
           so the title of a part, an article or a chapter, is in roman and
           the title of what contains it is in italics. A project document is
           an article with no container, and it stands alone. -->
      <xsl:if test="exists($title)">
        <xsl:variable name="part"
                      select="$work/@relation = $pj:terms/t:kinds/t:part/@name
                              and exists($container)"/>
        <pj:s>
          <xsl:apply-templates select="$title" mode="pj:title">
            <xsl:with-param name="part" select="$part"/>
          </xsl:apply-templates>
          <xsl:if test="$work/db:subtitle">
            <!-- The separator is roman, and a title that ends a sentence already has its stop. -->
            <xsl:value-of select="if (matches($title, '[.?!]$')) then ' ' else '. '"/>
            <xsl:apply-templates select="$work/db:subtitle" mode="pj:title">
              <xsl:with-param name="part" select="$part"/>
            </xsl:apply-templates>
          </xsl:if>
        </pj:s>
      </xsl:if>
      <!-- A translator follows the title. -->
      <xsl:if test="exists($translators)">
        <pj:s>
          <xsl:value-of select="pj:term(., 'translator', pj:names(., $translators, false()))"/>
        </pj:s>
      </xsl:if>
      <!-- A report number. A project document repeats its identifier here. -->
      <xsl:if test="$work/db:biblioid[@class = 'pubsnumber'] and not($internal)">
        <pj:s><xsl:value-of select="$work/db:biblioid[@class = 'pubsnumber']"/></pj:s>
      </xsl:if>
      <xsl:if test="$work/db:biblioid[@otherclass = 'standard']">
        <pj:s><xsl:value-of select="$work/db:biblioid[@otherclass = 'standard']"/></pj:s>
      </xsl:if>

      <!-- Where it appears. -->
      <xsl:if test="$work/@relation = 'article' and exists($container)">
        <pj:s>
          <!-- A journal needs no In, since its title is in italics and the
               title of the article is not. -->
          <xsl:if test="not($container/@relation = 'journal')">
            <xsl:value-of select="pj:term(., 'in') || ' '"/>
          </xsl:if>
          <cite><xsl:value-of select="$container/db:title"/></cite>
          <xsl:if test="$container/db:volumenum">
            <xsl:value-of select="' ' || $container/db:volumenum"/>
          </xsl:if>
          <xsl:if test="$container/db:issuenum">
            <xsl:value-of select="' (' || $container/db:issuenum || ')'"/>
          </xsl:if>
          <xsl:if test="$pages or $note">
            <xsl:value-of select="': ' || string-join(($note, $pages), ', ')"/>
          </xsl:if>
        </pj:s>
      </xsl:if>
      <xsl:if test="$work/@relation = 'chapter' and exists($container)">
        <pj:s>
          <xsl:value-of select="pj:term(., 'in') || ' '"/>
          <cite><xsl:value-of select="$container/db:title"/></cite>
          <xsl:if test="$container/(db:editor | db:authorgroup/db:editor)">
            <xsl:value-of select="', ' || pj:term(., 'edited-by') || ' ' ||
                pj:names(., $container/(db:editor | db:authorgroup/db:editor), false())"/>
          </xsl:if>
          <xsl:if test="$pages">
            <xsl:value-of select="', ' || $pages"/>
          </xsl:if>
        </pj:s>
      </xsl:if>
      <xsl:if test="$work/db:edition and not($internal)">
        <pj:s><xsl:value-of select="pj:edition(., $work/db:edition)"/></pj:s>
      </xsl:if>
      <xsl:for-each select="$series[@relation = 'series']">
        <pj:s>
          <xsl:value-of select="string-join((db:title, db:volumenum), ' ')"/>
        </pj:s>
      </xsl:for-each>
      <xsl:for-each select="($all/db:releaseinfo)[1]">
        <pj:s>
          <xsl:value-of select="if ($internal) then . else pj:term($self, 'version', .)"/>
        </pj:s>
      </xsl:for-each>
      <xsl:for-each select="$series[@relation = 'project']">
        <pj:s><xsl:value-of select="db:title"/></pj:s>
      </xsl:for-each>

      <!-- Who published it. -->
      <xsl:variable name="publisher" select="($all/db:publisher, $all/db:org)[1]"/>
      <xsl:if test="$publisher">
        <pj:s>
          <xsl:value-of select="pj:publisher($publisher)"/>
        </pj:s>
      </xsl:if>
      <xsl:if test="$work/db:date[@role = 'accessed']">
        <pj:s>
          <xsl:value-of select="pj:accessed(., ($work/db:date[@role = 'accessed'])[1])"/>
        </pj:s>
      </xsl:if>

      <!-- Where to find it: the DOI, or else the address of the source. The
           text of a link is for the writer, and the address is what prints. -->
      <xsl:for-each select="db:biblioid[@class = 'doi']">
        <xsl:variable name="url"
                      select="(@xlink:href, 'https://doi.org/' || normalize-space(.))[1]"/>
        <pj:s><a href="{$url}"><xsl:value-of select="$url"/></a></pj:s>
      </xsl:for-each>
      <xsl:for-each select="(db:bibliosource | $work/db:bibliosource)/db:link/@xlink:href">
        <pj:s><a href="{.}"><xsl:value-of select="."/></a></pj:s>
      </xsl:for-each>
    </xsl:variable>

    <xsl:call-template name="pj:sentences">
      <xsl:with-param name="sentences" select="$sentences"/>
    </xsl:call-template>
  </xsl:template>

  <!-- A title is in italics, except that of a part. -->
  <xsl:template match="db:title | db:subtitle" mode="pj:title">
    <xsl:param name="part" as="xs:boolean"/>
    <xsl:choose>
      <xsl:when test="$part"><xsl:value-of select="."/></xsl:when>
      <xsl:otherwise><cite><xsl:value-of select="."/></cite></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- The sentences of a reference, each closed by a full stop unless it
       already ends with a stop. -->
  <xsl:template name="pj:sentences">
    <xsl:param name="sentences" as="element(pj:s)*"/>
    <xsl:for-each select="$sentences">
      <xsl:if test="position() gt 1"><xsl:text> </xsl:text></xsl:if>
      <xsl:copy-of select="node()" copy-namespaces="no"/>
      <xsl:if test="not(matches(string(.), '[.?!]$'))">
        <xsl:text>.</xsl:text>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <!-- Labels -->

  <!-- A project document is an entry in the project set of the project,
       and it is cited by its identifier. The Schematron rules use the same
       definition. -->
  <xsl:function name="pj:project" as="xs:boolean">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="exists($entry/db:biblioset[@relation = 'project'])"/>
  </xsl:function>

  <!-- A standard is cited by its designation, which already holds its year. -->
  <xsl:function name="pj:standard" as="xs:boolean">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="exists($entry//db:biblioid[@otherclass = 'standard'])"/>
  </xsl:function>

  <!-- The sets of an entry. terms.xml lists the kinds that are groups, a
       series or the project, which say where the work is published or filed.
       The other sets are the chain, in the order of the file: the work that
       the entry cites, which is the first, and when that work is a part (an
       article or a chapter) the set that contains it, which is the second.
       An entry without sets is its own work. The Schematron rules of
       citations.sch make sure that the chain has this shape, so the
       container is the second set of the chain and a group is never one. -->
  <xsl:function name="pj:groups" as="element(db:biblioset)*">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="$entry/db:biblioset[@relation = $pj:terms/t:kinds/t:group/@name]"/>
  </xsl:function>

  <xsl:function name="pj:work" as="element()">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="(($entry/db:biblioset except pj:groups($entry))[1], $entry)[1]"/>
  </xsl:function>

  <xsl:function name="pj:container" as="element(db:biblioset)*">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="($entry/db:biblioset except pj:groups($entry)) except pj:work($entry)"/>
  </xsl:function>

  <!-- The GB/T 7714 letter of a kind of document, from terms.xml. A part, such
       as an article, has none, since it takes the letter of its container. -->
  <xsl:function name="pj:letter" as="xs:string">
    <xsl:param name="kind" as="xs:string"/>
    <xsl:variable name="letter" select="$pj:terms/t:kinds/t:kind[@name = $kind]/@letter"/>
    <xsl:sequence select="if (exists($letter)) then string($letter)
        else error(xs:QName('pj:missing-letter'),
                   'The kind &quot;' || $kind || '&quot; has no letter in terms.xml, so an entry in the cjk style cannot be marked with it.')"/>
  </xsl:function>

  <!-- Terms. The language of an entry selects a row of terms.xml, which says
       the style the entry is rendered in and the words it uses. -->
  <xsl:variable name="pj:terms" select="doc('terms.xml')/t:terms"/>

  <!-- The row for the language of an entry: the one with the longest tag that
       fits it. A tag fits its own language and the variants of a region, so
       en fits en-GB, and it fits no other extension of the tag. A language without a row stops the
       transformation, since its entry would be rendered with the wrong words. -->
  <xsl:function name="pj:language" as="element(t:language)">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="lang"
                  select="lower-case(string($entry/ancestor-or-self::*[@xml:lang][1]/@xml:lang))"/>
    <xsl:variable name="fits" select="$pj:terms/t:language !
        map{'row': ., 'length': max(tokenize(lower-case(@tag))[matches($lang, '^' || . || '(-[a-z]{2}|-[0-9]{3})?$')]
                                    ! string-length(.))}"/>
    <xsl:variable name="best"
                  select="sort($fits[exists(?length)], (), function($f) { -$f('length') })[1]"/>
    <xsl:sequence select="if (exists($best)) then $best('row')
        else error(xs:QName('pj:unsupported-language'),
                   'The entry ' || normalize-space($entry/db:abbrev) || ' is in &quot;' || $lang
                   || '&quot;, which has no row in terms.xml.')"/>
  </xsl:function>

  <xsl:function name="pj:style" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="string(pj:language($entry)/@style)"/>
  </xsl:function>

  <xsl:function name="pj:term" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="name" as="xs:string"/>
    <xsl:variable name="row" select="pj:language($entry)"/>
    <xsl:sequence select="if (exists($row/t:term[@name = $name])) then string($row/t:term[@name = $name][1])
        else error(xs:QName('pj:missing-term'),
                   'The terms of ' || $row/@tag || ' in terms.xml have no term ' || $name || '.')"/>
  </xsl:function>

  <!-- A term with a value in place of its %. -->
  <xsl:function name="pj:term" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="name" as="xs:string"/>
    <xsl:param name="value" as="xs:string"/>
    <xsl:variable name="term" select="pj:term($entry, $name)"/>
    <xsl:sequence select="substring-before($term, '%') || $value || substring-after($term, '%')"/>
  </xsl:function>

  <!-- An edition written as a whole number takes the term, and any other is
       printed as the source has it. -->
  <xsl:function name="pj:edition" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="edition" as="element()"/>
    <xsl:sequence select="if (matches($edition, '^\d+$')) then pj:term($entry, 'edition', string($edition))
                          else string($edition)"/>
  </xsl:function>

  <!-- The date of consultation is written as the entry has it, in the ISO form
       that the Schematron rules require, so that it needs no month names. -->
  <xsl:function name="pj:accessed" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="date" as="element()"/>
    <xsl:sequence select="pj:term($entry, 'accessed', normalize-space($date))"/>
  </xsl:function>

  <!-- The year of an entry is its first publication date, which the Schematron
       rules require to be four digits. The year 840 is written 0840, and the
       conversion to a number drops the zero. -->
  <xsl:function name="pj:year" as="xs:string?">
    <xsl:param name="entry" as="element()"/>
    <xsl:sequence select="($entry//db:pubdate[normalize-space()]
                           ! string(xs:integer(normalize-space(.))))[1]"/>
  </xsl:function>

  <!-- The date of a label: the year, with a lowercase letter when an author has
       two works in the same year, and, when the entry names one, its period
       in parentheses, as in 1872(明治5年). The punctuation is ASCII, since the
       documents are in English. -->
  <xsl:function name="pj:date-token" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="unknown" select="pj:term($entry, 'unknown')"/>
    <xsl:variable name="period"
                  select="normalize-space(($entry//db:date[@role = 'period'])[1])"/>
    <xsl:sequence select="
        (pj:year($entry), $unknown)[1]
        || normalize-space($entry/db:biblioid[@otherclass = 'suffix'])
        || (if ($period != '') then '(' || $period || ')' else '')"/>
  </xsl:function>

  <!-- What a reader sees in place of a citation: the abbrev, which holds the
       authors, and the date. A project document and a standard are already
       identified by their abbrev. -->
  <xsl:function name="pj:label" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:variable name="abbrev" select="normalize-space($entry/db:abbrev)"/>
    <xsl:sequence select="if (pj:project($entry) or pj:standard($entry)) then $abbrev
                          else $abbrev || ' ' || pj:date-token($entry)"/>
  </xsl:function>

  <!-- Chinese and Japanese entries follow GB/T 7714, which marks the kind of
       work with a letter after its title, as in [M] for a book, and stops a
       list of authors with a word that means "and others". -->
  <xsl:template match="db:biblioentry" mode="pj:reference-cjk">
    <xsl:variable name="self" select="."/>
    <xsl:variable name="work" select="pj:work(.)"/>
    <xsl:variable name="container" select="pj:container(.)"/>
    <xsl:variable name="series" select="pj:groups(.)"/>
    <xsl:variable name="all" select="$work | $container | $series"/>
    <xsl:variable name="analytic"
                  select="$work/@relation = ('article', 'chapter') and exists($container)"/>
    <xsl:variable name="journal" select="$analytic and $container/@relation = 'journal'"/>

    <xsl:variable name="authors"
                  select="$work/(db:author | db:authorgroup/db:author | db:orgname)"/>
    <xsl:variable name="editors"
                  select="$work/(db:editor | db:authorgroup/db:editor)"/>
    <xsl:variable name="translators" select="$all/db:othercredit[@class = 'translator']"/>
    <xsl:variable name="pages" select="($all/db:pagenums)[1]"/>
    <xsl:variable name="accessed" select="($work/db:date[@role = 'accessed'])[1]"/>
    <xsl:variable name="online" select="exists(db:bibliosource | $work/db:bibliosource)"/>
    <!-- A part takes the letter of what contains it, a paper in proceedings
         being [C], and a work takes the letter of its own kind. -->
    <xsl:variable name="letter" select="pj:letter(string(
        if ($analytic) then $container/@relation
        else ($work/@relation, db:bibliomisc[@role = 'type'])[1]))"/>
    <xsl:variable name="date" select="pj:date-token(.)"/>

    <xsl:variable name="sentences" as="element(pj:s)*">
      <xsl:choose>
        <xsl:when test="exists($authors)">
          <pj:s><xsl:value-of select="pj:cjk-names(., $authors)"/></pj:s>
        </xsl:when>
        <xsl:when test="exists($editors)">
          <pj:s><xsl:value-of select="pj:cjk-names(., $editors) || pj:term(., 'editor')"/></pj:s>
        </xsl:when>
      </xsl:choose>

      <pj:s>
        <xsl:value-of select="$work/db:title || '[' || $letter || (if ($online) then '/OL' else '') || ']'"/>
        <xsl:if test="$analytic and not($journal)">
          <xsl:value-of select="'//' || $container/db:title"/>
        </xsl:if>
      </pj:s>
      <xsl:if test="$journal">
        <pj:s>
          <xsl:value-of select="string-join(($container/db:title, $date), ', ')"/>
          <xsl:if test="$container/db:volumenum">
            <xsl:value-of select="', ' || $container/db:volumenum"/>
          </xsl:if>
          <xsl:if test="$container/db:issuenum">
            <xsl:value-of select="'(' || $container/db:issuenum || ')'"/>
          </xsl:if>
          <xsl:if test="$pages"><xsl:value-of select="': ' || $pages"/></xsl:if>
        </pj:s>
      </xsl:if>
      <xsl:if test="exists($translators)">
        <pj:s>
          <xsl:value-of select="pj:term(., 'translator',
                                        string-join($translators ! pj:cjk-name(.), ', '))"/>
        </pj:s>
      </xsl:if>
      <xsl:for-each select="$work/db:edition">
        <pj:s>
          <xsl:value-of select="pj:edition($self, .)"/>
        </pj:s>
      </xsl:for-each>

      <!-- Who published it, and when. -->
      <xsl:variable name="publisher" select="($all/db:publisher, $all/db:org)[1]"/>
      <xsl:variable name="where" select="
          string-join((normalize-space($publisher/db:address/db:city)[. != ''],
                       normalize-space(($publisher/db:publishername, $publisher/db:orgname)[1])[. != '']),
                      ': ')"/>
      <xsl:variable name="when" select="
          if ($journal) then ()
          else string-join(($where[. != ''], $date), ', ')
               || (if ($pages) then ': ' || $pages else '')"/>
      <xsl:variable name="access" select="
          if ($accessed) then pj:accessed(., $accessed) else ()"/>
      <xsl:if test="exists($when) or exists($access)">
        <pj:s><xsl:value-of select="string-join(($when, $access), ' ')"/></pj:s>
      </xsl:if>

      <xsl:for-each select="$series[@relation = 'series']">
        <pj:s><xsl:value-of select="string-join((db:title, db:volumenum), ' ')"/></pj:s>
      </xsl:for-each>
      <xsl:for-each select="($all/db:releaseinfo)[1]">
        <pj:s><xsl:value-of select="."/></pj:s>
      </xsl:for-each>

      <!-- Where to find it: the DOI, or else the address of the source. The
           text of a link is for the writer, and the address is what prints. -->
      <xsl:for-each select="db:biblioid[@class = 'doi']">
        <xsl:variable name="url"
                      select="(@xlink:href, 'https://doi.org/' || normalize-space(.))[1]"/>
        <pj:s><a href="{$url}"><xsl:value-of select="$url"/></a></pj:s>
      </xsl:for-each>
      <xsl:for-each select="(db:bibliosource | $work/db:bibliosource)/db:link/@xlink:href">
        <pj:s><a href="{.}"><xsl:value-of select="."/></a></pj:s>
      </xsl:for-each>
    </xsl:variable>

    <xsl:call-template name="pj:sentences">
      <xsl:with-param name="sentences" select="$sentences"/>
    </xsl:call-template>
  </xsl:template>

  <!-- Names -->

  <xsl:function name="pj:name" as="xs:string">
    <xsl:param name="author" as="element()"/>
    <xsl:param name="inverted" as="xs:boolean"/>
    <xsl:variable name="org" select="($author/self::db:orgname, $author/db:orgname)[1]"/>
    <xsl:variable name="n" select="($author/db:personname, $author)[1]"/>
    <xsl:variable name="given"
                  select="normalize-space(string-join($n/(db:givenname | db:firstname | db:othername), ' '))"/>
    <xsl:variable name="surname" select="normalize-space($n/db:surname)"/>
    <xsl:sequence select="
        if ($org) then normalize-space($org)
        else if ($surname = '') then normalize-space($n)
        else if ($given = '') then $surname
        else if ($inverted) then $surname || ', ' || $given
        else $given || ' ' || $surname"/>
  </xsl:function>

  <!-- A Chinese or Japanese name is the surname and then the given name, with
       nothing between them, whatever order the parts have in the source. A
       name without parts, such as a single name, is printed as it is. -->
  <xsl:function name="pj:cjk-name" as="xs:string">
    <xsl:param name="author" as="element()"/>
    <xsl:variable name="org" select="($author/self::db:orgname, $author/db:orgname)[1]"/>
    <xsl:variable name="n" select="($author/db:personname, $author)[1]"/>
    <xsl:sequence select="
        if ($org) then normalize-space($org)
        else if (not($n/db:surname)) then normalize-space($n)
        else normalize-space($n/db:surname)
             || normalize-space(string-join($n/(db:givenname | db:firstname), ''))
             || normalize-space(string-join($n/db:othername, ''))"/>
  </xsl:function>

  <!-- The stylesheets of DocBook print a name in a Japanese or Chinese text in
       a style that their code does not know, and stop on it, so the name is
       printed here in the same way as in the entries. -->
  <xsl:template match="db:personname[*][pj:style(.) = 'cjk']" mode="m:docbook">
    <span>
      <xsl:apply-templates select="." mode="m:attributes"/>
      <xsl:value-of select="pj:cjk-name(.)"/>
    </span>
  </xsl:template>

  <!-- A list of names has up to $full-list-limit names in full. A longer list
       stops at $shortened-list-length names and "et al.", which is shorter
       than Chicago's own limits, ten names and then seven. As in Chicago, only
       the first name is inverted. -->
  <xsl:variable name="full-list-limit" select="4"/>
  <xsl:variable name="shortened-list-length" select="3"/>

  <xsl:function name="pj:names" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="people" as="element()*"/>
    <xsl:param name="invert-first" as="xs:boolean"/>
    <xsl:variable name="truncated" select="count($people) gt $full-list-limit"/>
    <xsl:variable name="shown"
                  select="if ($truncated) then subsequence($people, 1, $shortened-list-length)
                          else $people"/>
    <xsl:variable name="names" as="xs:string*"
                  select="for $i in 1 to count($shown) return pj:name($shown[$i], $invert-first and $i = 1)"/>
    <xsl:sequence select="
        if ($truncated) then string-join($names, ', ') || ', ' || pj:term($entry, 'etal')
        else if (count($names) le 1) then string-join($names)
        else if (count($names) = 2)
             then $names[1] || (if ($invert-first) then ', ' else ' ') || pj:term($entry, 'and')
                  || ' ' || $names[2]
        else string-join($names[position() lt last()], ', ') || ', ' || pj:term($entry, 'and')
             || ' ' || $names[last()]"/>
  </xsl:function>

  <!-- The same limits as for the Chicago style, with the term of the language
       for "and others". Names are the surname and the given name with nothing between them. -->
  <xsl:function name="pj:cjk-names" as="xs:string">
    <xsl:param name="entry" as="element()"/>
    <xsl:param name="people" as="element()*"/>
    <xsl:variable name="truncated" select="count($people) gt $full-list-limit"/>
    <xsl:variable name="shown"
                  select="if ($truncated) then subsequence($people, 1, $shortened-list-length)
                          else $people"/>
    <xsl:sequence select="string-join(
        ($shown ! pj:cjk-name(.), if ($truncated) then pj:term($entry, 'etal') else ()), ', ')"/>
  </xsl:function>

  <xsl:function name="pj:publisher" as="xs:string">
    <xsl:param name="publisher" as="element()"/>
    <xsl:variable name="place" select="normalize-space($publisher/db:address/db:city)"/>
    <xsl:variable name="name"
                  select="normalize-space(($publisher/db:publishername, $publisher/db:orgname)[1])"/>
    <xsl:variable name="div" select="normalize-space($publisher/db:orgdiv)"/>
    <xsl:sequence select="string-join(
        (if ($place) then $place || ': ' || $name else $name, $div[. != '']),
        ', ')"/>
  </xsl:function>
</xsl:stylesheet>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-26

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.5

  ### Added

  - Dropped the other credits of bibliography entries, which the DocBook stylesheets cannot render.
  - Rendered English bibliography entries in an author-date style with italic titles, and expanded lists with the full reference.
  - Rendered Chinese and Japanese bibliography entries in the GB/T 7714 style, with period and Gregorian year dates.
  - Built the label of an entry from its authors and its dates.
  - Read the terms of an entry from the file of its language.
-->
