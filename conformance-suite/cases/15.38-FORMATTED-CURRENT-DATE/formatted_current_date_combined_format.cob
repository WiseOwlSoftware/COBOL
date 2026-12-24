      *>--- conformance-case
      *> id: formatted_current_date_combined_format
      *> rules: [AR-15.38.3-2, 2014-AR-15.34.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.34.2 AR2: "The content of argument-1 shall be a
      *> combined date and time format." The legal side: an extended
      *> and a basic combined format, each a date format, the letter T
      *> and a time format of the same kind.
      *>
      *> The date and the time are the system's, so none is shown.
      *> TEST-FORMATTED-DATETIME returns 0 for a value that is valid
      *> for the format (§2014:15.85.3 RV1), and the separators stand
      *> where the format has them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT PIC X(19).
       01  BAS PIC X(15).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-CURRENT-DATE
               ("YYYY-MM-DDThh:mm:ss") TO EXT.
           IF FUNCTION TEST-FORMATTED-DATETIME
               ("YYYY-MM-DDThh:mm:ss" EXT) = 0
               DISPLAY "EXTENDED VALID"
           ELSE
               DISPLAY "EXTENDED NOT VALID".
           DISPLAY EXT (5:1) EXT (8:1) EXT (11:1) EXT (14:1)
               EXT (17:1).
           MOVE FUNCTION FORMATTED-CURRENT-DATE
               ("YYYYMMDDThhmmss") TO BAS.
           IF FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" BAS) = 0
               DISPLAY "BASIC VALID"
           ELSE
               DISPLAY "BASIC NOT VALID".
           DISPLAY BAS (9:1).
           STOP RUN.
