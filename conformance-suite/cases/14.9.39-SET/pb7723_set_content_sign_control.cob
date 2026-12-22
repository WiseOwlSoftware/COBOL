*>--- conformance-case
*> id: pb7723_set_content_sign_control
*> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31, 2014-FMT-14.9.35.1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7723OK.
      *> The conforming control of pb7723_set_content_sign_of_unsigned_item at COBOL-2014
      *> and COBOL-2023: an unsigned item without the SIGN phrase, a signed one with it
      *> (14.9.39.3 SR31, 2014 14.9.35.2 SR31).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U PIC 999.
       01 S PIC S999 SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN.
           SET CONTENT OF U TO FARTHEST-FROM-ZERO.
           DISPLAY "U FARTHEST " U.
           SET CONTENT OF U TO NEAREST-TO-ZERO.
           DISPLAY "U NEAREST " U.
           SET CONTENT OF S TO FARTHEST-FROM-ZERO SIGN NEGATIVE.
           DISPLAY "S FARTHEST " S.
           SET CONTENT OF S TO NEAREST-TO-ZERO SIGN POSITIVE.
           DISPLAY "S NEAREST " S.
           STOP RUN.
