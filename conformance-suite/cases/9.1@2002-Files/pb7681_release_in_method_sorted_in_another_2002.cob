      *>--- conformance-case
      *> id: pb7681_release_in_method_sorted_in_another_2002
      *> rules: [2002-SR-9.1.17-p2]
      *> accept: [2002, 2014, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7681, the legal side. SF is an SD of an OBJECT, which
      *> every method shares. SORTER sorts SF; its input procedure
      *> invokes PUTTER, whose RELEASEs are then in the range of that
      *> input procedure (§2002:14.8.36.3 GR9). PUTTER also merges SF.
      *> SF is a sort file, so §2002:9.1.17 takes no RELEASE away. The
      *> SORT writes A01 B02, the MERGE adds A99. Fails if the SORT of
      *> another method is not counted.
       IDENTIFICATION DIVISION.
       CLASS-ID. RMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RMF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "RMF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "RMSF.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       SD SF.
       01 SR.
          05 SK PIC X(3).
       WORKING-STORAGE SECTION.
       01 SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SORTER.
       PROCEDURE DIVISION.
       M-P.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-P
               GIVING F1
           GOBACK.
       IN-P.
           INVOKE SELF "PUTTER".
       END METHOD SORTER.
       IDENTIFICATION DIVISION.
       METHOD-ID. PUTTER.
       PROCEDURE DIVISION.
       P-P.
           IF SW = "N"
               MOVE "Y" TO SW
               MOVE "B02" TO SK
               RELEASE SR
               MOVE "A01" TO SK
               RELEASE SR
           ELSE
               OPEN OUTPUT F2
               MOVE "A99" TO R2
               WRITE R2
               CLOSE F2
               MERGE SF ON ASCENDING KEY SK
                   USING F1 F2 OUTPUT PROCEDURE IS O-P
           END-IF
           GOBACK.
       O-P.
           MOVE "N" TO SW
           PERFORM UNTIL SW = "Y"
               RETURN SF AT END MOVE "Y" TO SW
                   NOT AT END DISPLAY SK
               END-RETURN
           END-PERFORM.
       END METHOD PUTTER.
       END OBJECT.
       END CLASS RMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RMC.
       PROCEDURE DIVISION.
           INVOKE RMC "New" RETURNING O
           INVOKE O "SORTER"
           INVOKE O "PUTTER"
           STOP RUN.
       END PROGRAM RMMAIN.
