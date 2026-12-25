      *>--- conformance-case
      *> id: g2-global-cd-constant
      *> rules: [2002-SR-13.16.25.2-1, 2002-GR-13.16.25.3-1,
      *>    2014-FMT-13.2.1, GR-13.18.27.4-1, FMT-13.18.27.2,
      *>    SR-13.18.27.3-1, 2014-SR-13.18.27.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.25.2 SR1 - "The GLOBAL clause may be specified
      *> only in the following entries": a) a constant entry (KCONST),
      *> b) a level-1 entry of the file (CHK-REC), working-storage
      *> (WG), local-storage (LG) and linkage (LK-G) sections,
      *> d) a file description entry (GF, RF-F) and e) a
      *> report description entry. Each granted form is ACCEPTED.
      *> §2002:13.16.25.3 GR1 - each name so described is a global
      *> name; "All data-names subordinate to a global name are
      *> global names" (WG-A, WG-B, GF-REC, GDE) and "All
      *> condition-names associated with a global name are global
      *> names" (WG-IS-AAA). GR2: the contained program G2GLB01I
      *> references each without describing it again.
      *> Derivation (KCONST is "GLOBALK" wherever written,
      *> §2002:13.9.3 GR1):
      *>   OUTER GLOBALK LOCALK  - the outer program's own view.
      *>   INNER GLOBALK         - the constant is global.
      *>   INNER 88 TRUE         - WG-A is "AAA", its 88 is global.
      *>   INNER LG=LLL          - the local-storage level 1 item.
      *>   OUTER WG-A=BBB WG-B=2 - the inner MOVEs reached the one
      *>                           shared item.
      *>   OUTER 88 FALSE        - WG-A is no longer "AAA".
      *>   OUTER GF-REC=FREC     - GF (FD IS GLOBAL) was written by the
      *>                           contained program (SR3 permits its
      *>                           I/O there) and is read back here.
      *>   OUTER LC=1            - GRPT (RD IS GLOBAL) and its detail
      *>                           GDE were INITIATEd and GENERATEd in
      *>                           the contained program (13.12.3 GR1):
      *>                           with no PAGE clause GDE's LINE PLUS 1
      *>                           prints at line 1 (13.16.33.3 GR5c,
      *>                           GR6), which LINE-COUNTER then names.
      *>                           The report file is not read back (its
      *>                           record structure is the implementor's).
      *>   CHK is never opened: its record CHK-REC is the file-section
      *>   level-1 entry.
      *> Fails if any granted placement is refused, or if a name is
      *> not visible (compile error) or not shared in the contained
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GLB01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "g2glb01f.txt".
           SELECT RF-F ASSIGN TO "g2glb01r.txt".
           SELECT CHK ASSIGN TO "g2glb01c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  GF IS GLOBAL.
       01  GF-REC PIC X(4).
       FD  RF-F IS GLOBAL REPORT IS GRPT.
       FD  CHK.
       01  CHK-REC PIC X IS GLOBAL.
       WORKING-STORAGE SECTION.
       01  WG IS GLOBAL.
           05 WG-A PIC X(3) VALUE "AAA".
              88 WG-IS-AAA VALUE "AAA".
           05 WG-B PIC 9 VALUE 1.
           05 WG-BX REDEFINES WG-B PIC X.
       01  WS-LC PIC Z IS GLOBAL.
       01  KCONST CONSTANT IS GLOBAL AS "GLOBALK".
       01  KLOCAL CONSTANT AS "LOCALK".
       LOCAL-STORAGE SECTION.
       01  LG PIC X(3) IS GLOBAL VALUE "LLL".
       LINKAGE SECTION.
       01  LK-G PIC X IS GLOBAL.
       REPORT SECTION.
       RD  GRPT IS GLOBAL.
       01  GDE TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "RPT1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OUTER " KCONST " " KLOCAL
           CALL "G2GLB01I"
           DISPLAY "OUTER WG-A=" WG-A " WG-B=" WG-BX
           IF WG-IS-AAA
               DISPLAY "OUTER 88 TRUE"
           ELSE
               DISPLAY "OUTER 88 FALSE"
           END-IF
           OPEN INPUT GF
           READ GF
               AT END DISPLAY "OUTER GF EMPTY"
               NOT AT END DISPLAY "OUTER GF-REC=" GF-REC
           END-READ
           CLOSE GF
           DISPLAY "OUTER LC=" WS-LC
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GLB01I.
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "INNER " KCONST
           IF WG-IS-AAA
               DISPLAY "INNER 88 TRUE"
           ELSE
               DISPLAY "INNER 88 FALSE"
           END-IF
           DISPLAY "INNER LG=" LG
           MOVE "BBB" TO WG-A
           MOVE 2 TO WG-B
           OPEN OUTPUT GF
           MOVE "FREC" TO GF-REC
           WRITE GF-REC
           CLOSE GF
           OPEN OUTPUT RF-F
           INITIATE GRPT
           GENERATE GDE
           MOVE LINE-COUNTER OF GRPT TO WS-LC
           TERMINATE GRPT
           CLOSE RF-F
           EXIT PROGRAM.
       END PROGRAM G2GLB01I.
       END PROGRAM G2GLB01.
