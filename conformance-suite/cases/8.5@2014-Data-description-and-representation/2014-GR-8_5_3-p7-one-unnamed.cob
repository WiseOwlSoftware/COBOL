      *>--- conformance-case
      *> id: 2014-GR-8_5_3-p7-one-unnamed
      *> rules: [2014-GR-8.5.3-p7]
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.3 p7. A refusal: the PICTURE clause of AMT names a
      *> locale in the prototype and none in the calling program. The
      *> LOCALE phrases match when neither names a locale or both name
      *> one with the same external identification, so the two REC-T
      *> are not equivalent and the argument of the CALL does not
      *> conform. Its conforming twin is
      *> 2014-GR-8_5_3-p7-one-unnamed-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS "fr_FR".
       DATA DIVISION.
       LINKAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE LB SIZE 14.
       01 P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM LOCSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS "fr_FR".
       REPOSITORY.
           PROGRAM LOCSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE SIZE 14.
       01 R TYPE REC-T.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO TAG OF R
           CALL LOCSUB USING R
           DISPLAY TAG OF R
           STOP RUN.
       END PROGRAM LOCMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS "fr_FR".
       DATA DIVISION.
       LINKAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 TAG PIC X(4).
          05 AMT PIC +9(5).99 LOCALE LB SIZE 14.
       01 P TYPE REC-T.
       PROCEDURE DIVISION USING P.
           DISPLAY TAG OF P
           MOVE "WXYZ" TO TAG OF P
           GOBACK.
       END PROGRAM LOCSUB.
