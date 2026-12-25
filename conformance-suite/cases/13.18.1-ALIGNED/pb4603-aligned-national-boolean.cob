      *>--- conformance-case
      *> id: pb4603-aligned-national-boolean
      *> rules: [SR-13.18.1.3-1, 2014-SR-13.18.1.2-1,
      *>    2002-SR-13.16.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb4603-aligned-national-boolean-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.1.3 SR1: "The ALIGNED clause may be specified only
      *> for a bit group item or an elementary bit data item."
      *> §2002:13.16.1.2 SR1 and §2014:13.18.1.2 SR1 say the same.
      *> B is a boolean item, but its usage is national: it is no bit
      *> data item. A compiler that asks for the category boolean and
      *> not for the usage bit accepts it. (kb/Work PB4603)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4603NBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  B PIC 1(4) USAGE NATIONAL ALIGNED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
