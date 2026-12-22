*>--- conformance-case
*> id: pb7703-alphanumeric-edited-under-strong-type
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7703. SR1 of reference modification (§2002:8.4.2.3.2, §2014:8.4.2.3.2, §2023:8.4.3.3.3) admits "an alphanumeric-edited
      *> data item that is not subordinate to a strongly-typed group item" and "a national-edited data item that is not subordinate to a
      *> strongly-typed group item".

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7703A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 E PIC XX/XX.
       01 V TYPE TS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY E(1:1)
           STOP RUN.
