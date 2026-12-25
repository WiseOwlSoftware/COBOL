      *>--- conformance-case
      *> id: call_argument_corresponds_by_position
      *> rules: [GR-14.9.4.4-2, FMT-14.9.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.4 GR2: "This correspondence is positional and not
      *> by name equivalence." "The first argument corresponds to the
      *> first formal parameter, the second to the second".
      *> Each called program names its formal parameters B and A, the
      *> reverse of the arguments A and B. The first CALL passes A B by
      *> reference: the program sees B=AAAA and its MOVE to B changes
      *> the A of the caller. The second passes B A by content: nothing
      *> of the caller changes. The third calls the contained program
      *> AS NESTED.
      *> A compiler that matches the names displays B=BBBB in the first
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CACPM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       M-P.
           CALL "CACPS" USING A B
               ON EXCEPTION DISPLAY "F1 ON-EXC (WRONG)"
           END-CALL
           DISPLAY "F1 AFTER A=" A " B=" B
           CALL "CACPS" USING BY CONTENT B A
               ON EXCEPTION DISPLAY "F2 ON-EXC (WRONG)"
           END-CALL
           DISPLAY "F2 AFTER A=" A " B=" B
           CALL "CACPN" AS NESTED USING A B
           DISPLAY "F3 AFTER A=" A " B=" B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CACPN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC X(4).
       01 A PIC X(4).
       PROCEDURE DIVISION USING B A.
       N-P.
           DISPLAY "N SEES B=" B " A=" A
           MOVE "3333" TO B
           GOBACK.
       END PROGRAM CACPN.
       END PROGRAM CACPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CACPS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC X(4).
       01 A PIC X(4).
       PROCEDURE DIVISION USING B A.
       S-P.
           DISPLAY "S SEES B=" B " A=" A
           MOVE "1111" TO B
           GOBACK.
       END PROGRAM CACPS.
