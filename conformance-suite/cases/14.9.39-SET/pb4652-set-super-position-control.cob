      *>--- conformance-case
      *> id: pb4652-set-super-position-control
      *> rules: [SR-14.9.39.3-9, 2014-SR-14.9.35.2-9,
      *>    2002-SR-14.8.35.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb4652-set-super-position: the predefined object
      *> reference SUPER is not specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           SET O TO NULL.
           DISPLAY "DONE"
           STOP RUN.
