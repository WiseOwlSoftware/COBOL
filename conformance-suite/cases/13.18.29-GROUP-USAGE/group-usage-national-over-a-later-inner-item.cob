      *>--- conformance-case
      *> id: group-usage-national-over-a-later-inner-item
      *> rules: [2002-SR-13.16.27.2-3, 2014-SR-13.18.29.2-3,
      *>    SR-13.18.29.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group-usage-national-over-a-later-inner-item-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR3 (§2002:13.16.27.2 SR3, §2014:13.18.29.2
      *> SR3): "All elementary items subordinate to the subject of the
      *> entry shall be explicitly or implicitly described as usage
      *> national." A and B are national; C, the last item, in the group
      *> S, is of usage display. A compiler that checks the first item
      *> only, or only the items directly below G, accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNLATER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  A PIC N(2).
           05  S.
               10  B PIC N.
<<             10  C PIC 9(2) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
