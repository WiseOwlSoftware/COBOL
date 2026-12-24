      *>--- conformance-case
      *> id: feature_name_in_an_assign_clause
      *> rules: [2002-GR-8.3.1.1.2-p3, 2014-GR-8.3.1.1.2-p3,
      *>    GR-8.3.2.3.1-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p3: "Within an implementation, a given
      *> system-name shall not belong to more than one of the
      *> following types of system-names: device-name, feature-name,
      *> and switch-name."
      *> The harness gives a feature-name, so by this rule it is no
      *> device-name. The one system-name the ASSIGN clause takes is a
      *> device-name (§2002:12.3.4.1), so the source is
      *> illegal on every implementation. Without this rule an
      *> implementor could list the word as a device-name too, and it
      *> would be legal.
      *> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGNFEAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO SUITE-FEATURE.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
