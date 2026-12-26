<?xml version="1.0" encoding="utf-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  Rules for citing sources, which the DocBook schema cannot express.

  The rules look up the entries a document cites, so run them on a document
  with its XIncludes resolved. See the Bibliography section of the shared
  Documentation chapter of the playbook for the conventions they enforce.
-->
<schema xmlns="http://purl.oclc.org/dsdl/schematron">
  <ns prefix="db" uri="http://docbook.org/ns/docbook"/>
  <ns prefix="t" uri="urn:papillon-journey:terms"/>
  <ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema"/>
  <ns prefix="xlink" uri="http://www.w3.org/1999/xlink"/>

  <!--
    The stylesheets assume documents written in English: the brackets, the
    separators, and the punctuation of every reference are ASCII, and a label
    in Chinese or Japanese sits inside English text. A document in another
    language would need its own punctuation, so its root must say it is
    English, and the rule fails until the stylesheets are extended.
  -->
  <pattern id="documents-are-english">
    <rule context="/db:article | /db:book">
      <assert test="@xml:lang = 'en-GB'">
        A document must declare xml:lang="en-GB", the language the citation
        punctuation is designed for.
      </assert>
    </rule>
  </pattern>

  <!--
    The stylesheets render an entry in the style and with the terms of its
    language, which they read in terms.xml, next to the stylesheets. An entry
    declares its own language, and the language must have a row in that file,
    which says whether its entries are in the western or the cjk style and
    gives the terms of the language: "et al.", "n.d.", "translated by", and so
    on. A language without a row, or a Chinese entry that does not say its
    script, would be rendered with the wrong terms, so the rule fails until a
    row is written. To admit a language, add its row to terms.xml.
  -->
  <pattern id="entries-have-a-supported-language">
    <rule context="db:biblioentry">
      <let name="lang" value="lower-case(string(@xml:lang))"/>
      <let name="fits" value="doc('terms.xml')/t:terms/t:language
          [tokenize(lower-case(@tag))[matches($lang, '^' || . || '(-[a-z]{2}|-[0-9]{3})?$')]]"/>
      <assert test="@xml:lang">
        The entry "<value-of select="normalize-space(db:abbrev)"/>" must declare
        its own xml:lang, since the language selects how it is rendered.
      </assert>
      <assert test="empty(@xml:lang) or exists($fits)">
        The entry "<value-of select="normalize-space(db:abbrev)"/>" is in
        "<value-of select="@xml:lang"/>", which has no row in terms.xml. The
        languages with a row are
        <value-of select="string-join(doc('terms.xml')/t:terms/t:language/@tag, ' ')"/>.
        Add a row for the language, or give the entry a language that has one.
      </assert>
    </rule>
  </pattern>

  <!--
    A citation is only a wrapper that renders its references as one bracketed
    group. Text typed inside it would render as plain text, with no link, and
    a mistyped label would go unnoticed.
  -->
  <pattern id="citation-wraps-bibliorefs">
    <rule context="db:citation">
      <assert test="db:biblioref">
        A citation must wrap at least one biblioref, for example
        &lt;citation&gt;&lt;biblioref linkend="floyd-1967"/&gt;&lt;/citation&gt;.
      </assert>
      <assert test="not(text()[normalize-space()]) and not(*[not(self::db:biblioref)])">
        A citation must contain only biblioref elements, with no text of its own.
      </assert>
    </rule>
  </pattern>

  <!--
    A reference renders the label of the entry it points to, which begins with
    its abbrev, so a reference to an entry without one renders an empty label. A reference must also
    point to a bibliography entry, a biblioentry, not to any other element
    that happens to carry an identifier. A missing target is not reported here, since
    validation against the DocBook schema already catches it.
  -->
  <pattern id="biblioref-targets-entries">
    <rule context="db:biblioref">
      <assert test="parent::db:citation or parent::db:bibliomixed">
        A biblioref must be inside a citation, or a bibliomixed of an expanded
        list. The stylesheet renders its label in those two places only.
      </assert>
      <let name="target" value="id(@linkend)"/>
      <assert test="empty($target) or $target[self::db:biblioentry]">
        A biblioref must point to a biblioentry, but
        "<value-of select="@linkend"/>" points to a
        <value-of select="local-name($target)"/>.
      </assert>
      <assert test="empty($target) or not($target[self::db:biblioentry])
                    or normalize-space($target/db:abbrev)">
        The entry "<value-of select="@linkend"/>" has no abbrev, so a
        reference to it would render an empty label.
      </assert>
    </rule>
  </pattern>

  <!--
    The label readers see is built from the abbrev and the date of the entry,
    so the abbrev holds only the authors, in every language, with no comma.
    A project document and a standard are the two exceptions, since they are
    identified by their abbrev alone.

    Author and date    Floyd, Hoare and Dijkstra, Cerone et al., OASIS,
                       福澤諭吉・小幡篤次郎, 張三等, or the title when
                       there is no author
    Standard           ISO 8601-1:2019
    Project document   γ, or ββ: Defining a vision for a chapter of a book
  -->
  <pattern id="abbrev-format">
    <rule context="db:biblioentry/db:abbrev">
      <let name="label" value="normalize-space(.)"/>
      <let name="entry" value=".."/>
      <let name="project" value="exists($entry/db:biblioset[@relation = 'project'])"/>
      <let name="standard" value="exists($entry//db:biblioid[@otherclass = 'standard'])"/>
      <assert test="if ($project) then matches($label, '^[\p{IsGreek}\d]+(: [^:]+)?$')
                    else not(matches($label, '^\p{IsGreek}'))
                         and (if ($standard) then matches($label, '^[^,: ]+ [^,: ]+:\d{4}$')
                              else not(matches($label, '[,:]')) and not(matches($label, '\d{4}[a-z]?$')))">
        The abbrev "<value-of select="$label"/>" does not follow a label format:
        use the authors alone, as "Surname", "Surname and Surname" or
        "Surname et al.", with no year and no comma; "Organisation reference:Year"
        for a standard; or, for an entry in the project set of the
        project, and only for such an entry, a project document identifier in
        Greek numerals.
      </assert>
    </rule>
  </pattern>

  <!--
    The date of the label comes from the entry. A publication date is the
    year alone, in four digits, and the year 840 is written 0840. An unknown
    date is left out. The date of consultation is printed as it is written, so
    it must be an ISO date of the calendar, as in 2026-07-16. The suffix that
    tells two works of an author in the same year apart is one lowercase
    letter.
  -->
  <pattern id="entry-dates">
    <rule context="db:biblioentry//db:pubdate[normalize-space(.)]">
      <assert test="matches(normalize-space(.), '^\d{4}$')">
        The publication date "<value-of select="."/>" must be a year of four
        digits, as in 1969, with a zero in front of a year before 1000. Leave
        the date out when it is unknown, and put a period such as a dynasty in
        a date whose role is period.
      </assert>
    </rule>
    <rule context="db:biblioentry//db:date[@role = 'accessed']">
      <assert test="matches(normalize-space(.), '^\d{4}-\d{2}-\d{2}$')
                    and normalize-space(.) castable as xs:date">
        The date of consultation "<value-of select="."/>" must be a date of the
        calendar in the form YYYY-MM-DD, as in 2026-07-16.
      </assert>
    </rule>
    <rule context="db:biblioentry//db:biblioid[@otherclass = 'suffix']">
      <assert test="matches(normalize-space(.), '^[a-z]$')">
        The suffix "<value-of select="."/>" must be one lowercase letter.
      </assert>
    </rule>
  </pattern>

  <!--
    Two works of an author in the same year share a label, so each takes a
    suffix, a for the first. The writer orders them by title, as Chicago does,
    in the order of the language of the titles, so the rules check that the
    suffixes are there and are not repeated, and leave their order alone.
  -->
  <pattern id="suffixes-tell-labels-apart">
    <rule context="db:biblioentry[empty(db:biblioset[@relation = 'project'])]
                                 [empty(.//db:biblioid[@otherclass = 'standard'])]">
      <let name="self" value="."/>
      <let name="abbrev" value="normalize-space(db:abbrev)"/>
      <let name="year" value="normalize-space((.//db:pubdate[normalize-space()])[1])"/>
      <let name="period" value="normalize-space((.//db:date[@role = 'period'])[1])"/>
      <let name="twins" value="//db:biblioentry[not(. is $self)]
          [normalize-space(db:abbrev) = $abbrev]
          [normalize-space((.//db:date[@role = 'period'])[1]) = $period]
          [normalize-space((.//db:pubdate[normalize-space()])[1]) = $year]"/>
      <let name="suffix" value="normalize-space(db:biblioid[@otherclass = 'suffix'])"/>
      <assert test="empty($twins) or $suffix != ''">
        The entry "<value-of select="$abbrev"/>" shares its authors and its year
        with another entry, so it needs a suffix: add a biblioid whose otherclass
        is suffix, holding a, b, and so on in the order of the titles.
      </assert>
      <assert test="empty($twins) or empty($twins[normalize-space(db:biblioid[@otherclass = 'suffix']) = $suffix])">
        The suffix "<value-of select="$suffix"/>" of the entry "<value-of select="$abbrev"/>"
        is already used by another entry with the same authors and year.
      </assert>
    </rule>
  </pattern>

  <!--
    Every entry says what kind of work it cites, from the list of kinds in
    terms.xml. An entry with sets says it in the relation of each set, which
    names what the set is: the article, the journal that holds it, the series.
    An entry without sets says it in a bibliomisc whose role is type, directly
    under the entry. The role of a set is not used, since the relation
    already says what it is. The cjk style marks a work with the letter of
    its kind, which is why the list holds nothing else.
  -->
  <pattern id="entries-say-their-kind">
    <rule context="db:biblioset">
      <let name="kinds" value="doc('terms.xml')/t:terms/t:kinds"/>
      <assert test="not(@role)">
        A biblioset takes no role, since its relation says what it is. Use a
        relation such as journal or series in place of a role.
      </assert>
      <assert test="@relation = $kinds/*/@name">
        The relation "<value-of select="@relation"/>" of a biblioset is not a kind
        listed in terms.xml, which are
        <value-of select="string-join($kinds/*/@name, ', ')"/>.
      </assert>
    </rule>
    <rule context="db:biblioentry[empty(db:biblioset)]">
      <let name="kinds" value="doc('terms.xml')/t:terms/t:kinds"/>
      <let name="types" value="db:bibliomisc[@role = 'type']"/>
      <assert test="count($types) = 1">
        The entry "<value-of select="normalize-space(db:abbrev)"/>" has no sets, so it
        must state its kind in one bibliomisc whose role is type.
      </assert>
      <assert test="empty($types) or normalize-space($types[1]) = $kinds/t:kind/@name">
        The type "<value-of select="normalize-space($types[1])"/>" of the entry
        "<value-of select="normalize-space(db:abbrev)"/>" is not a kind of document
        listed in terms.xml, which are
        <value-of select="string-join($kinds/t:kind/@name, ', ')"/>.
      </assert>
    </rule>
    <rule context="db:biblioentry[exists(db:biblioset)]/db:bibliomisc[@role = 'type'] | db:biblioset/db:bibliomisc[@role = 'type']">
      <assert test="false()">
        A type belongs to an entry without sets. An entry with sets says its
        kind in the relation of its sets.
      </assert>
    </rule>
  </pattern>

  <!--
    The sets of an entry fall into two kinds, which terms.xml lists.

    - The chain is the work that the entry cites and, when that work is a
      part (an article or a chapter), the set that contains it: a journal,
      a book, or proceedings. A part comes first and its container second.
    - A group says where the work is published or filed, a series or the
      project. It is not cited and it contains nothing, so the chain stops
      before it.

    The rules find the chain by taking the sets whose relation is not a group,
    in the order of the file. A set that follows a group is therefore out of
    place, and so is a second set that does not follow a part. The renderer
    prints "In" before the container alone, which these rules make certain is
    the second set of the chain, so a series, being a group, never gets it.
  -->
  <pattern id="entries-have-a-chain">
    <rule context="db:biblioentry[exists(db:biblioset)]">
      <let name="kinds" value="doc('terms.xml')/t:terms/t:kinds"/>
      <let name="groups" value="$kinds/t:group/@name"/>
      <let name="parts" value="$kinds/t:part/@name"/>
      <let name="containers" value="$kinds/t:kind[@container = 'yes']/@name"/>
      <let name="chain" value="db:biblioset[not(@relation = $groups)]"/>
      <let name="label" value="normalize-space(db:abbrev)"/>
      <assert test="exists($chain)">
        The entry "<value-of select="$label"/>" has only groups, such as a series, and
        no set for the work that it cites.
      </assert>
      <assert test="count($chain) le 2">
        The entry "<value-of select="$label"/>" has <value-of select="count($chain)"/> sets that are not
        groups. It may have a part and its container, or one work.
      </assert>
      <assert test="count($chain) ne 2 or $chain[1]/@relation = $parts">
        In the entry "<value-of select="$label"/>", the second set contains nothing, since the
        first, "<value-of select="$chain[1]/@relation"/>", is not a part. A part is one of
        <value-of select="string-join($parts, ', ')"/>, and it comes first, followed by its container.
      </assert>
      <assert test="count($chain) ne 2 or not($chain[1]/@relation = $parts)
                    or $chain[2]/@relation = $containers">
        In the entry "<value-of select="$label"/>", a "<value-of select="$chain[2]/@relation"/>" cannot contain
        a set of the kind "<value-of select="$chain[1]/@relation"/>". A container is one of
        <value-of select="string-join($containers, ', ')"/>.
      </assert>
      <assert test="empty(db:biblioset[@relation = $groups]/following-sibling::db:biblioset[not(@relation = $groups)])">
        In the entry "<value-of select="$label"/>", a group, such as a series, comes before a set
        of the chain. The groups come last.
      </assert>
      <assert test="every $group in $groups satisfies count(db:biblioset[@relation = $group]) le 1">
        The entry "<value-of select="$label"/>" has two sets of the same group. It may have one series
        and one project.
      </assert>
      <assert test="empty($chain[1][@relation = $parts]) or count($chain) ge 2
                    or exists(db:biblioset[@relation = 'project'])">
        The entry "<value-of select="$label"/>" cites a set of the kind "<value-of select="$chain[1]/@relation"/>" without
        the set that contains it. Only a project document may do that.
      </assert>
    </rule>
  </pattern>

  <!--
    A bibliography holds up to three standard divisions, in this order, and
    an entry goes in the one that suits it best.

    - Project documents holds the entries of the project's own documents,
      the ones with a set whose relation is project.
    - Sources holds the other entries that the text cites.
    - Epigraphs holds the entries that only epigraphs cite, so an entry that
      an epigraph and the text both cite belongs to Sources.

    A document may add divisions of its own, which are more specific, and
    the rules say nothing about them. A division that would be empty is left
    out, since DocBook requires an entry in each, so the rules cannot ask
    that all three be present.
  -->
  <pattern id="bibliography-divisions">
    <rule context="db:bibliography/db:bibliodiv">
      <let name="title" value="normalize-space(db:title)"/>
      <let name="project" value="db:biblioentry[db:biblioset[@relation = 'project']]"/>
      <let name="epigraph" value="db:biblioentry[
          let $id := @xml:id, $refs := //db:biblioref[@linkend = $id]
          return exists($refs) and (every $ref in $refs satisfies
                 exists($ref/ancestor::db:attribution[parent::db:epigraph]))]"/>
      <assert test="$title ne 'Project documents' or count($project) = count(db:biblioentry)">
        The division "Project documents" holds only documents of the project, and
        <value-of select="string-join((db:biblioentry except $project)/db:abbrev ! normalize-space(.), ', ')"/>
        is not one. Move it to Sources.
      </assert>
      <assert test="$title ne 'Epigraphs' or count($epigraph) = count(db:biblioentry)">
        The division "Epigraphs" holds only entries that epigraphs alone cite, and
        <value-of select="string-join((db:biblioentry except $epigraph)/db:abbrev ! normalize-space(.), ', ')"/>
        is not one. Move it to Sources, or to Project documents if it is a document of the project.
      </assert>
      <assert test="$title ne 'Sources' or empty(db:biblioentry intersect $project)">
        The division "Sources" holds no document of the project, and
        <value-of select="string-join((db:biblioentry intersect $project)/db:abbrev ! normalize-space(.), ', ')"/>
        is one. Move it to Project documents.
      </assert>
      <assert test="$title ne 'Sources' or empty(db:biblioentry intersect $epigraph)">
        The division "Sources" holds no entry that only epigraphs cite, and
        <value-of select="string-join((db:biblioentry intersect $epigraph)/db:abbrev ! normalize-space(.), ', ')"/>
        is one. Move it to Epigraphs.
      </assert>
      <assert test="$title ne 'Project documents'
                    or empty(preceding-sibling::db:bibliodiv[normalize-space(db:title) = ('Sources', 'Epigraphs')])">
        The division "Project documents" comes before "Sources" and "Epigraphs".
      </assert>
      <assert test="$title ne 'Sources'
                    or empty(preceding-sibling::db:bibliodiv[normalize-space(db:title) = 'Epigraphs'])">
        The division "Sources" comes before "Epigraphs".
      </assert>
    </rule>
  </pattern>

  <!--
    An epigraph is a quotation in Chinese or Japanese, so its language must
    have a row in the cjk style of terms.xml, and the entry it cites must be
    in that style too, since the attribution prints the title in the marks of
    the language. The attribution holds one citation of one reference, which
    prints the author and the title, and nothing else but text, such as the
    place of the quotation in the source. A personname would say the author
    twice. An epigraph that has no text yet is a placeholder and is left alone.
  -->
  <pattern id="epigraphs-quote-a-cjk-source">
    <rule context="db:epigraph[normalize-space(.)]">
      <let name="lang" value="lower-case(string(ancestor-or-self::*[@xml:lang][1]/@xml:lang))"/>
      <let name="cjk" value="doc('terms.xml')/t:terms/t:language[@style = 'cjk']
          [tokenize(lower-case(@tag))[matches($lang, '^' || . || '(-[a-z]{2}|-[0-9]{3})?$')]]"/>
      <assert test="exists($cjk)">
        An epigraph must be in Chinese or Japanese, with the script of Chinese:
        "<value-of select="$lang"/>" has no row in the cjk style of terms.xml.
      </assert>
      <assert test="exists(db:attribution)">
        An epigraph must have an attribution that cites its source.
      </assert>
    </rule>
    <rule context="db:epigraph[normalize-space(.)]/db:attribution">
      <let name="target" value="id((db:citation/db:biblioref)[1]/@linkend)"/>
      <let name="lang" value="lower-case(string($target/@xml:lang))"/>
      <let name="cjk" value="doc('terms.xml')/t:terms/t:language[@style = 'cjk']
          [tokenize(lower-case(@tag))[matches($lang, '^' || . || '(-[a-z]{2}|-[0-9]{3})?$')]]"/>
      <assert test="count(db:citation) = 1 and count(db:citation/db:biblioref) = 1">
        The attribution of an epigraph must hold one citation of one biblioref.
      </assert>
      <assert test="empty(*[not(self::db:citation)])">
        The attribution of an epigraph holds a citation and text only. The
        author is printed from the entry, so a personname or another element
        would repeat it.
      </assert>
      <assert test="empty($target) or exists($cjk)">
        The entry "<value-of select="$target/@xml:id"/>" cited by an epigraph must be
        in Chinese or Japanese, in the cjk style of terms.xml.
      </assert>
    </rule>
  </pattern>

  <!--
    An entry says where to find its source once: by a DOI when it has one, and
    otherwise by the address of the source, in a bibliosource of class uri that
    holds one link. A source that is not a DOI can move or disappear, so the
    date when the address was last seen goes beside it. The stylesheets print
    the address of the link and not its text, and they do not read a biblioid
    of class uri, so such an element would lose the address without a message.
  -->
  <pattern id="entries-have-one-address">
    <rule context="db:biblioid[@class = 'uri']">
      <assert test="false()">
        A web address goes in a bibliosource of class uri that holds a link, not
        in a biblioid.
      </assert>
    </rule>
    <rule context="db:biblioentry">
      <assert test="empty(.//db:biblioid[@class = 'doi']) or empty(.//db:bibliosource)">
        An entry has a DOI or a bibliosource, not both. Keep the DOI, which does
        not change.
      </assert>
      <assert test="count(.//db:bibliosource) le 1">
        An entry has one bibliosource.
      </assert>
    </rule>
    <rule context="db:bibliosource">
      <assert test="@class = 'uri' and count(db:link) = 1 and normalize-space(db:link/@xlink:href)">
        A bibliosource must have class="uri" and hold one link with an xlink:href.
      </assert>
      <assert test="exists(../db:date[@role = 'accessed'])">
        The address of "<value-of select="normalize-space(db:link/@xlink:href)"/>" needs
        the date when it was last seen, in a date whose role is accessed, next to the
        bibliosource.
      </assert>
    </rule>
  </pattern>

  <!--
    The identifier of an entry is the name of its file, so that the file of a
    reference is found from the reference. The base URI of an entry is the file
    it was included from. A project document, which is an entry in the
    project set of the project, is the exception: it is named after its
    path in the documentation tree, and its identifier is that path in Greek
    numerals, as its abbrev is.
  -->
  <pattern id="entry-ids-are-file-names">
    <rule context="db:biblioentry[empty(db:biblioset[@relation = 'project'])]">
      <assert test="tokenize(base-uri(.), '/')[last()] = @xml:id || '.xml'">
        The identifier "<value-of select="@xml:id"/>" of an entry must be the name
        of its file, without .xml, but the file is
        "<value-of select="tokenize(base-uri(.), '/')[last()]"/>".
      </assert>
    </rule>
  </pattern>

  <!--
    The entries of a bibliography are biblioentry elements, which store the
    data and leave the layout to the stylesheet. A bibliomixed holds free-form
    text, so it is used for one purpose only: to wrap a biblioref in a
    bibliolist whose role is expanded, since a bibliolist cannot hold a
    biblioref directly.
  -->
  <pattern id="bibliolists-point-to-entries">
    <rule context="db:bibliolist">
      <assert test="@role = 'expanded'">
        A bibliolist must have the role expanded, so that its entries print in
        full.
      </assert>
      <assert test="empty(db:biblioentry)">
        A bibliolist points to entries and does not hold them. Include the entry
        in the bibliography of the document, and point to it here with a
        bibliomixed that wraps a biblioref.
      </assert>
    </rule>
  </pattern>

  <pattern id="bibliomixed-wraps-a-biblioref">
    <rule context="db:bibliomixed">
      <assert test="parent::db:bibliolist[@role = 'expanded']">
        A bibliomixed must be inside a bibliolist whose role is expanded.
        The entries of a bibliography are biblioentry elements.
      </assert>
      <assert test="count(*) = 1 and db:biblioref and not(text()[normalize-space()])">
        A bibliomixed must contain a single biblioref and nothing else.
      </assert>
    </rule>
  </pattern>
</schema>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-26

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.5

  ### Added

  - Introduced the citation Schematron rules.
-->
