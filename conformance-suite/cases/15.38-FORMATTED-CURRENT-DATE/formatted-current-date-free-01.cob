*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-formatted-current-date-no-function-word
*> rules: [FMT-15.38.2]
*> portable: unverified
*>---
      *> ISO §2023:15.38.2 prints "FUNCTION FORMATTED-CURRENT-DATE ( argument-1 )" with BOTH words UNDERLINED, and an
      *> underlined word in a general format is a REQUIRED word. §2023:8.4.3.2.3 SR2 states the one exception and its
      *> boundary: "If intrinsic-function-name-1 or the ALL phrase is specified in the REPOSITORY paragraph …
      *> the word FUNCTION may be omitted from the function-identifier; otherwise the word FUNCTION is required."
      *> No REPOSITORY paragraph is written here and no data item of that name is declared, so the bare name is
      *> not a function-identifier and there is no other reading to fall back on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NFCDKW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(15).
       PROCEDURE DIVISION.
           MOVE FORMATTED-CURRENT-DATE("YYYYMMDDThhmmss") TO W-S
           STOP RUN.
       END PROGRAM L1NFCDKW.
*>--- test
*> id: l1-formatted-current-date-two-arguments
*> rules: [FMT-15.38.2]
*> portable: unverified
*>---
      *> ISO §2023:15.38.2 prints "FUNCTION FORMATTED-CURRENT-DATE ( argument-1 )" — ONE argument, unbracketed and
      *> without an ellipsis, so the format admits neither a second argument nor a repetition. §2023:15.38.3 supplies
      *> rules for argument-1 only, and §2023:15.38 gives the function no offset-from-UTC argument at all (unlike
      *> §2023:15.40.2 FORMATTED-DATETIME and §2023:15.41.2 FORMATTED-TIME, whose formats print one in brackets). A
      *> two-argument reference does not match the general format and shall be rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NFCDAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(15).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-CURRENT-DATE("YYYYMMDDThhmmss" 1)
               TO W-S
           STOP RUN.
       END PROGRAM L1NFCDAR.
