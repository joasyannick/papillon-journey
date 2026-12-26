<?xml version="1.0" encoding="utf-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  Rules for the way the project's documents are written, which the DocBook
  schema allows but the conventions of the playbook narrow. The rules about
  citing sources are in citations.sch.

  Run them on a document with its XIncludes resolved. See the Project layout
  section of the shared Documentation chapter of the playbook for the
  conventions they enforce.
-->
<schema xmlns="http://purl.oclc.org/dsdl/schematron">
  <ns prefix="db" uri="http://docbook.org/ns/docbook"/>

  <!--
    A paragraph is a simpara. The schema requires a para inside a formalpara,
    which is the one place where it is used, and a para anywhere else would
    allow a list or a table inside the paragraph, which the documents do not
    use.
  -->
  <pattern id="paragraphs-are-simparas">
    <rule context="db:para">
      <assert test="parent::db:formalpara">
        Use simpara for a paragraph. A para is allowed only as the content of a
        formalpara.
      </assert>
    </rule>
  </pattern>

  <!--
    A name is written with its surname first, in every language, so that the
    parts of a name read the same in the source of a Western, a Chinese and a
    Japanese entry. The stylesheets order the parts of a name for the language
    of the entry, whatever their order in the source. A name with no surname,
    such as a single name, has no part to put first.
  -->
  <pattern id="surnames-come-first">
    <rule context="db:personname[db:surname]">
      <assert test="empty(db:surname[1]/preceding-sibling::*[self::db:givenname or self::db:firstname or self::db:othername])">
        Write the surname of "<value-of select="string-join(*, ' ')"/>" before its
        given names.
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

  - Introduced the convention Schematron rules.
-->
