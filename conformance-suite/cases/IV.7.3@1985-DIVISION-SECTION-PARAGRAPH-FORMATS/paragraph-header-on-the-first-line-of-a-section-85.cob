      *>--- conformance-case
      *> id: paragraph-header-on-the-first-line-of-a-section-85
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: paragraph-headers-on-lines-of-their-own-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.3.3 p2: "The paragraph header or paragraph-name
      *> starts in area A of any line following the first line of a
      *> division or a section." The marked line is the first line of
      *> the Configuration Section, and the SOURCE-COMPUTER paragraph
      *> header stands in it, behind the section header.
      *> Fails if only a paragraph-name of the Procedure Division is
      *> held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HDRLINE.
       ENVIRONMENT DIVISION.
<<     CONFIGURATION SECTION. SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HEADERS".
           STOP RUN.
