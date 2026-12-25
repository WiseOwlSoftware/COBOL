      *>--- conformance-case
      *> id: address-of-a-strong-group-inside-a-strong-group
      *> rules: [2002-SR-8.4.2.11.2-2, 2014-SR-8.4.2.11.2-2,
      *>    SR-8.4.3.11.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.3 SR2 (§2002:8.4.2.11.2 SR2, §2014:8.4.2.11.2
      *> SR2): "Identifier-1 shall not reference an object reference or
      *> an elementary item subordinate to a strongly-typed group
      *> item."
      *> G-IN is subordinate to the strongly-typed group S, but it is a
      *> group of a strong type itself and no elementary item, so its
      *> address may be taken. It is a pointer restricted to T-IN
      *> (GR2), which B, a based item of that type, takes: B is G-IN,
      *> and what is stored in one is read in the other. Fails if the
      *> address of every item subordinate to a strongly-typed group is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADSTRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-IN IS TYPEDEF STRONG.
          05 T-A PIC X(4).
       01 T-OUT IS TYPEDEF STRONG.
          05 T-F PIC X(4).
          05 G-IN TYPE T-IN.
       01 T-PT IS TYPEDEF USAGE POINTER TO T-IN.
       01 S TYPE T-OUT.
       01 B TYPE T-IN BASED.
       01 P TYPE T-PT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "WXYZ" TO T-F OF S
           MOVE "ABCD" TO T-A OF G-IN OF S
           SET P TO ADDRESS OF G-IN OF S
           SET ADDRESS OF B TO P
           DISPLAY T-A OF B
           MOVE "EFGH" TO T-A OF B
           DISPLAY T-A OF G-IN OF S
           STOP RUN.
       END PROGRAM ADSTRG.
