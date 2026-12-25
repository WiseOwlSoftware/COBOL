*>--- conformance-case
*> id: pb7723_set_content_sign_control
*> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31, 2014-FMT-14.9.35.1,
*>    GR-14.9.39.4-32, FMT-14.9.39.2, GR-14.9.39.1-p1]
*> accept: {from: 2014}
*> source-format: free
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
       01  U-E PIC ZZ9.
       01  S-E PIC +999.
       PROCEDURE DIVISION.
       MAIN.
           SET CONTENT OF U TO FARTHEST-FROM-ZERO.
           MOVE U TO U-E
           DISPLAY "U FARTHEST " U-E.
           SET CONTENT OF U TO NEAREST-TO-ZERO.
           MOVE U TO U-E
           DISPLAY "U NEAREST " U-E.
           SET CONTENT OF S TO FARTHEST-FROM-ZERO SIGN NEGATIVE.
           MOVE S TO S-E
           DISPLAY "S FARTHEST " S-E.
           SET CONTENT OF S TO NEAREST-TO-ZERO SIGN POSITIVE.
           MOVE S TO S-E
           DISPLAY "S NEAREST " S-E.
           STOP RUN.
