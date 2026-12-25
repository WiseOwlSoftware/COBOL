      *>--- conformance-case
      *> id: call-omitted-not-optional-with-sections-control
      *> rules: [GR-14.2.3-3, 2014-GR-14.2.3-3, 2002-GR-14.1.3-3,
      *>    SR-14.9.4.3-24, 2014-SR-14.9.4.2-24, 2002-SR-14.8.4.2-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR3 (§2014:14.2.3 and §2002:14.1.3 likewise). The
      *> control of call-omitted-not-optional-with-sections: OMITTED is
      *> the argument of L-C, which has the OPTIONAL phrase in the
      *> header of a division with sections.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "OMITSECS" AS NESTED USING W-A W-A OMITTED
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
