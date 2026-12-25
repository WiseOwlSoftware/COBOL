      *>--- conformance-case
      *> id: global-data-name-duplicated-by-an-earlier-item
      *> rules: [1985-SR-X.4.6.3-2, 1985-SR-IV.4.3.8.1-p2,
      *>    2014-SR-8.4.1-p3, SR-8.4.2.1-p3, SR-13.18.27.3-1]
      *> flag: {kind: syntax, at: [85, 2014, 2023], conflict: "both
      *>    entries describe an item of the name DUP-NAME, and the
      *>    second has the GLOBAL clause"}
      *> control: global-data-name-duplicated-by-an-earlier-item-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.3 SR2: "the data description entries for any two
      *> data items for which the same data-name is specified must not
      *> include the GLOBAL clause". §2023:8.4.2.1 (§1985:IV.4.3.8.1)
      *> says the same of the name of a global item and of "any other
      *> data item". Of the two items of the name DUP-NAME only the
      *> later has the GLOBAL clause. No statement refers to either.
      *> Fails if a compiler looks for the clause in the first entry of
      *> the name only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18GL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
<<         02  DUP-NAME PIC X.
<<     01  DUP-NAME PIC X VALUE "A" GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "OK".
           STOP RUN.
