      *>--- conformance-case
      *> id: pb7029-identification-paragraphs-85
      *> rules: [1985-GR-VI.3.1-p1, 1985-GR-VI.3.2-p1,
      *>    1985-FMT-VI.3.2.1.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.1 p1, "The Identification Division is required in a COBOL source program. In addition,
      *> the user may include the date the program is written and such other information as desired
      *> under the paragraphs in the general format". §1985:VI.3.2 p1, "The name of the program must be
      *> given in the first paragraph, which is the PROGRAM-ID paragraph. The other paragraphs are
      *> optional and may be included in this division at the user's choice, in order of presentation
      *> shown by the general format".
      *> Two programs: IDFULL writes every optional paragraph, AUTHOR, INSTALLATION, DATE-WRITTEN,
      *> SECURITY, in that order after its PROGRAM-ID paragraph; IDBARE, which it calls, has the Identification
      *> Division with its PROGRAM-ID paragraph alone. Each must translate and run: expected
      *> FULL, BARE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDFULL.
       AUTHOR. A PROGRAMMER.
       INSTALLATION. A SITE.
       DATE-WRITTEN. 12 DECEMBER 1985.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       F1.
           DISPLAY "FULL".
           CALL "IDBARE".
           STOP RUN.
       END PROGRAM IDFULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDBARE.
       PROCEDURE DIVISION.
       B1.
           DISPLAY "BARE".
           EXIT PROGRAM.
       END PROGRAM IDBARE.
