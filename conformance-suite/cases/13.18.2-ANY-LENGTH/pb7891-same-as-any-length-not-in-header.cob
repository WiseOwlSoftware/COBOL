      *>--- conformance-case
      *> id: pb7891-same-as-any-length-not-in-header
      *> rules: [SR-13.18.2.3-3, 2002-SR-13.16.2.2-2,
      *>    GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> B takes the ANY LENGTH clause of A (§2023:13.18.49.4 GR1). In
      *> a contained program §2023:13.18.2.3 SR3 says of the subject
      *> that it "shall be referenced in its procedure division
      *> header", and B is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891D.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       01 B SAME AS A.
       PROCEDURE DIVISION USING A.
       SUB-PARA.
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM PB7891D.
