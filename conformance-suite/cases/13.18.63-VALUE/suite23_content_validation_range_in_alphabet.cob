      *>--- conformance-case
      *> id: suite23_content_validation_range_in_alphabet
      *> rules: [SR-13.18.63.3-36,
      *>    2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28,
      *>    SR-13.18.63.3-38]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36 gives a content validation entry SR26
      *> and SR31: in REV "C" is less than "A", and IN names REV for
      *> the range. REV puts C, B, A before every other character, so
      *> the range is those three whatever the native sequence is
      *> (§2023:12.3.7.4 GR7k3). B is allowed, D and Z are not.
      *> Fails if IN is refused, or the range is taken in another
      *> sequence, where "C" is not less than "A": §2014:13.18.63.2
      *> SR31 (§2002:13.16.61.2 SR28) asks that "the value of literal-5
      *> shall be less than the value of literal-6", in the runtime
      *> collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VCRA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X.
               88  VALUES "C" THRU "A" IN REV ARE VALID.
       01  S PIC X
           VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR A
           VALIDATE-STATUS "N" WHEN NO ERROR ON CONTENT FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "B" TO A.
           VALIDATE R.
           DISPLAY "B " S.
           MOVE "D" TO A.
           VALIDATE R.
           DISPLAY "D " S.
           MOVE "Z" TO A.
           VALIDATE R.
           DISPLAY "Z " S.
           STOP RUN.
