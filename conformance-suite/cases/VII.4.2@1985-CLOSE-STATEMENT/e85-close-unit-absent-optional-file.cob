      *>--- conformance-case
      *> id: e85-close-unit-absent-optional-file
      *> rules: [1985-GR-VII.4.2.4-5]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.2.4 GR5: "If an optional input file is not
      *> present, no end-of-file or reel/unit processing is performed
      *> for the file and the file position indicator and the current
      *> volume pointer are unchanged." The file position indicator
      *> still shows an optional input file that is not present, so the
      *> READ after CLOSE UNIT meets the at end condition, status 10. A
      *> CLOSE UNIT that ends the open mode of the file, or that spoils
      *> the indicator, gives a status 4x and no line END. The CLOSE
      *> shows only the class of its status (0: the second character
      *> depends on the medium, §1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL S ASSIGN TO "E85A11.DAT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  S-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S.
       D1-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT S.
           DISPLAY "OPEN " ST.
           CLOSE S UNIT.
           DISPLAY "CLOSE UNIT " ST (1:1).
           READ S AT END DISPLAY "END " ST.
           CLOSE S.
           DISPLAY "CLOSE " ST.
           STOP RUN.
