<?xml version="1.0" encoding="UTF-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  Builds the project's published documents. Each document goes through the
  same checks, in this order, and the build stops at the first one that fails:

  1. XInclude resolution.
  2. DocBook RELAX NG validation, including that every ID reference
     (linkend and similar) points to an element that exists.
  3. The citation rules in templates/citations.sch.
  4. The convention rules in templates/conventions.sch.
  5. HTML rendering with the xslTNG stylesheets.

  Run it from the repository root; see the toolchain chapter of the playbook.
-->
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                version="3.1">
  <p:option name="output-dir" as="xs:string"
            select="resolve-uri('build/', static-base-uri())"/>
  <p:option name="resources" as="xs:string"
            select="resolve-uri('tools/docbook/5.1/xsltng/2.5.0/resources/',
                                static-base-uri())"/>

  <p:variable name="docbook-schema"
              select="resolve-uri('tools/docbook/5.1/docbook.rng', static-base-uri())"/>
  <p:variable name="citation-rules"
              select="resolve-uri('templates/citations.sch', static-base-uri())"/>
  <p:variable name="convention-rules"
              select="resolve-uri('templates/conventions.sch', static-base-uri())"/>

  <!-- The documents to build, each with the stylesheet that renders it. -->
  <p:for-each>
    <p:with-input select="/documents/document">
      <p:inline>
        <documents>
          <document source="01-vision/vision.xml"
                    stylesheet="templates/article.xsl"
                    output="vision.html"/>
          <document source="02-lifecycle-management/02-playbook/playbook.xml"
                    stylesheet="templates/book.xsl"
                    output="playbook.html"/>
        </documents>
      </p:inline>
    </p:with-input>

    <p:variable name="source"
                select="resolve-uri(/document/@source, static-base-uri())"/>
    <p:variable name="stylesheet"
                select="resolve-uri(/document/@stylesheet, static-base-uri())"/>
    <p:variable name="output"
                select="resolve-uri(/document/@output, $output-dir)"/>

    <p:load href="{$source}" message="Building {$source}"/>
    <p:xinclude message="  Resolving XIncludes"/>
    <p:validate-with-relax-ng assert-valid="true"
                              dtd-id-idref-warnings="true"
                              message="  Validating against DocBook 5.1">
      <p:with-input port="schema" href="{$docbook-schema}"/>
    </p:validate-with-relax-ng>
    <p:validate-with-schematron assert-valid="true"
                                message="  Checking the citation rules">
      <p:with-input port="schema" href="{$citation-rules}"/>
    </p:validate-with-schematron>
    <p:validate-with-schematron assert-valid="true"
                                message="  Checking the conventions">
      <p:with-input port="schema" href="{$convention-rules}"/>
    </p:validate-with-schematron>
    <p:xslt message="  Rendering HTML">
      <p:with-input port="stylesheet" href="{$stylesheet}"/>
      <p:with-option name="parameters"
                     select="map{ 'resource-base-uri': $resources }"/>
    </p:xslt>
    <p:store href="{$output}" message="  Writing {$output}"/>
  </p:for-each>
  <p:sink/>
</p:declare-step>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-26

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.5

  ### Added

  - Started the build pipeline that checks and renders the vision and the playbook.
-->
