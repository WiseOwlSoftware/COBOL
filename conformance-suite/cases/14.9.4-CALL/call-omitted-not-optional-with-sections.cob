      *>--- conformance-case
      *> id: call-omitted-not-optional-with-sections
      *> rules: [GR-14.2.3-3, 2014-GR-14.2.3-3, 2002-GR-14.1.3-3,
      *>    SR-14.9.4.3-24, 2014-SR-14.9.4.2-24, 2002-SR-14.8.4.2-21]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The omitted argument and the header without OPTIONAL show in the source text."}
      *> control: call-omitted-not-optional-with-sections-control
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR3: "If the OPTIONAL phrase is specified for
      *> data-name-1, the OMITTED phrase may be specified as the
      *> corresponding argument; otherwise, the OMITTED phrase shall
      *> not be specified as the corresponding argument." (§2014:14.2.3
      *> and §2002:14.1.3 likewise.) The rule is of FORMATS 1 AND 2:
      *> the called program has a section after its header (format 1).
      *> The marked statement omits the argument of L-B, which has no
      *> OPTIONAL phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "OMITSECS" AS NESTED USING W-A OMITTED W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITSECS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC 9(4).
       01  L-B PIC 9(4).
       01  L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B OPTIONAL L-C.
       S1 SECTION.
       P1.
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           GOBACK.
       END PROGRAM OMITSECS.
       END PROGRAM OMITSEC.
