*>--- conformance-case
*> id: pb7723_set_content_sign_of_unsigned_item
*> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7723SU.
      *> SET CONTENT OF an unsigned item with the SIGN phrase.
      *> COBOL-2014, 14.9.35.2 SR31 a): "If identifier-14 describes an unsigned numeric item,
      *> the SIGN phrase shall not be specified."  Refused there.
      *> COBOL-2023, 14.9.39.3 SR31 has two arms, both for the positive and the negative
      *> value of a signed item, and no rule for an unsigned one.  Accepted there: the value
      *> of 14.9.39.4 GR32 with a positive sign, 999 and 001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           SET CONTENT OF U TO FARTHEST-FROM-ZERO SIGN POSITIVE.
           DISPLAY "FARTHEST " U.
           SET CONTENT OF U TO NEAREST-TO-ZERO SIGN POSITIVE.
           DISPLAY "NEAREST " U.
           STOP RUN.
