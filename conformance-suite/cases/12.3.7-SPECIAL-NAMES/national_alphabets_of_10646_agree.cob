      *>--- conformance-case
      *> id: national_alphabets_of_10646_agree
      *> rules: [2002-FMT-12.2.6.1, 2014-FMT-12.3.6.1,
      *>    2002-GR-12.2.6.3-7, 2014-GR-12.3.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.1, alphabet-name-clause: FOR NATIONAL IS takes
      *> NATIVE, UCS-4, UTF-8 and UTF-16, and FOR ALPHANUMERIC may be
      *> written or not.
      *> §2002:12.2.6.3 GR7 relates each character of UTF-8 and of
      *> UTF-16 to the native character of the UCS-4 character it was
      *> transformed from, so the symbolic character of position 66 is
      *> the same one in the three. Position 43 of STANDARD-2, the
      *> international reference version of ISO/IEC 646, is the
      *> asterisk. The program is refused where a phrase is not known.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPH10646.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NN FOR NATIONAL IS NATIVE
           ALPHABET U32 FOR NATIONAL IS UCS-4
           ALPHABET U08 FOR NATIONAL IS UTF-8
           ALPHABET U16 FOR NATIONAL IS UTF-16
           ALPHABET S2 FOR ALPHANUMERIC IS STANDARD-2
           SYMBOLIC CHARACTERS FOR NATIONAL A32 IS 66 IN U32
           SYMBOLIC CHARACTERS FOR NATIONAL A08 IS 66 IN U08
           SYMBOLIC CHARACTERS FOR NATIONAL A16 IS 66 IN U16
           SYMBOLIC CHARACTERS STAR IS 43 IN S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE A32 TO N
           IF N = A08 DISPLAY "UTF-8" ELSE DISPLAY "UTF-8 NOT" END-IF
           IF N = A16 DISPLAY "UTF-16" ELSE DISPLAY "UTF-16 NOT" END-IF
           MOVE STAR TO X
           DISPLAY "STANDARD-2 " X
           STOP RUN.
