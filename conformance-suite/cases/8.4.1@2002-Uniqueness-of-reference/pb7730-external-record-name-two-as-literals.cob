      *>--- conformance-case
      *> id: pb7730-external-record-name-two-as-literals
      *> rules: [2002-SR-8.4.1.1-p3, 2014-SR-8.4.1-p3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7730. §2002:8.4.1.1: "the same data-name shall not
      *> be used as the name of an external record and as the name of
      *> any other external data item described in the run unit";
      *> §2014:8.4.1 and §2023:8.4.2.1 say the same of "the same name".
      *> The AS literals externalize two records, and both have the
      *> data-name R. The rule is about the name the source refers by
      *> ("Every user-defined name in a source element", the clause
      *> begins), not about the externalized name, whose uniqueness is
      *> the EXTERNAL clause's own rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(4) EXTERNAL AS "RA7730".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM PB7730G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7730GB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(4) EXTERNAL AS "RB7730".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
       END PROGRAM PB7730GB.
