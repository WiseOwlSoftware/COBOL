      *>--- conformance-case
      *> id: 2014-GR-7_3_14_3-1
      *> rules: [2014-GR-7.3.14.3-1, 2014-SR-7.3.14.2-7,
      *>    2002-SR-7.2.13.2-7, SR-7.3.16.3-7]
      *> accept: {from: 2002}
      *> files: [P7S3IF.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.4 GR1 (§2014:7.3.14.3, §2002:7.2.13.3): text-1 and
      *> text-2 "are not part of the IF compiler directive line", and
      *> their words "are subject to the matching and replacing rules
      *> of the COPY statement and the REPLACE statement".
      *> §2023:7.3.16.3 SR7 (§2014:7.3.14.2, §2002:7.2.13.2): the
      *> phrases of the directive stand all in the source text, and
      *> "text-1 and text-2 are not considered phrases of the IF
      *> directive", so text-2, after ELSE, may take library text, as
      *> text-1 may.
      *> XV is 1. A directive line "is not affected by the replacing
      *> action of a COPY statement or a REPLACE statement" (§2023:7.3.4
      *> GR1), so replacing XV by YV does not change the choice. ZZ
      *> becomes the literal of the COPY statement and TAG that of
      *> REPLACE.
      *> Fails if a COPY statement after the last phrase is refused or
      *> left out, or if the texts are not replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3IFD.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE XV AS 1
       >>DEFINE YV AS 2
       REPLACE ==TAG== BY =="REPLACED"== ==XV== BY ==YV==.
       >>IF XV = 1
           COPY P7S3IF REPLACING ==ZZ== BY =="COPY-TEXT-1"==.
           DISPLAY TAG.
       >>END-IF
       >>IF XV = 2
           DISPLAY "WRONG-DIRECTIVE-REPLACED".
       >>ELSE
           COPY P7S3IF REPLACING ==ZZ== BY =="COPY-TEXT-2"==.
           DISPLAY TAG.
       >>END-IF
           STOP RUN.
