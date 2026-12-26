<?xml version="1.0" encoding="UTF-8"?>
<!--
  SPDX-FileCopyrightText: 2026 Chrysalide Learning
  SPDX-FileCopyrightText: 2026 Joas Yannick Kinouani
  SPDX-License-Identifier: GPL-3.0-or-later
-->
<!--
  Checks one document against one Schematron schema, after resolving its
  XIncludes. It stops with an error and a report of the failed assertions when
  the document does not pass, and prints nothing more when it does.

  Both options are file paths, relative to the directory where the command runs.
-->
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                version="3.1">
  <p:option name="document" as="xs:string" required="true"/>
  <p:option name="schema" as="xs:string" required="true"/>

  <p:load href="{p:urify($document)}"/>
  <p:xinclude/>
  <p:validate-with-schematron assert-valid="true">
    <p:with-input port="schema" href="{p:urify($schema)}"/>
  </p:validate-with-schematron>
  <p:sink/>
</p:declare-step>
<!--
  # Changelog

  ## Product Story 1 — 2026-12-24

  ### Authors

  - Joas Yannick Kinouani

  ### Agents

  - Claude Code: Sonnet 5.5

  ### Added

  - Started a generic Schematron check for documents.
-->
