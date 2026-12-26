      *>--- conformance-case
      *> id: 2014-GR-7_3_10_3-1
      *> rules: [2014-GR-7.3.10.3-1, 2014-SR-7.3.10.2-9,
      *>    2002-SR-7.2.10.2-9, SR-7.3.13.3-9]
      *> accept: {from: 2002}
      *> files: [P7S3EV.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR1 (§2014:7.3.10.3, §2002:7.2.10.3): text-1 and
      *> text-2 "are not part of the EVALUATE compiler directive line",
      *> and their words "are subject to the matching and replacing
      *> rules of the COPY statement and the REPLACE statement".
      *> §2014:7.3.10.2 SR9 (§2002:7.2.10.2 SR9): the phrases of the
      *> directive stand all in the source text, and "text-1 and text-2
      *> are not considered phrases of the EVALUATE directive", so
      *> text-2, after WHEN OTHER, may take library text.
      *> XV is 1. A directive line "is not affected by the replacing
      *> action of a COPY statement or a REPLACE statement" (§2023:7.3.4
      *> GR1), so replacing XV by YV does not change the choice. ZZ
      *> becomes the literal of the COPY statement and TAG that of
      *> REPLACE.
      *> Fails if a COPY statement after the last phrase is refused or
      *> left out, or if the texts are not replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3EVD.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE XV AS 1
       >>DEFINE YV AS 2
       REPLACE ==TAG== BY =="REPLACED"== ==XV== BY ==YV==.
       >>EVALUATE XV
       >>WHEN 2
           DISPLAY "WRONG-DIRECTIVE-REPLACED".
       >>WHEN OTHER
           COPY P7S3EV REPLACING ==ZZ== BY =="COPY-TEXT-2"==.
           DISPLAY TAG.
       >>END-EVALUATE
           STOP RUN.
