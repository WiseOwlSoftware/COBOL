      *>--- conformance-case
      *> id: external_items_of_one_name_in_two_records
      *> rules: [SR-8.4.2.1-p3, 2014-SR-8.4.1-p3, 2002-SR-8.4.1.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1 (§2014:8.4.1 and §2023:8.4.2.1 likewise): "the
      *> same data-name shall not be used as the name of an external
      *> record and as the name of any other external data item
      *> described in the run unit." REC-B is the name of two
      *> external data items, one in each of two external records,
      *> and of no external record, so the rule does not touch it
      *> and qualification makes each reference unique.
      *> Fails if a compiler refuses every second use of the name of an
      *> external item, or gives the two one storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-A IS EXTERNAL.
           05 REC-B PIC X.
       01  GRP-B IS EXTERNAL.
           05 REC-B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO REC-B OF GRP-A.
           MOVE "B" TO REC-B OF GRP-B.
           DISPLAY GRP-A GRP-B.
           STOP RUN.
