      *>--- conformance-case
      *> id: w85_pb7024_pin_library_name
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.7, 1985-GR-IV.4.2.2.1.1-9,
      *>    1985-SR-X.1.3.8-L2.1]
      *> accept: [85]
      *> files: [W85PLIB/W85PLTX.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The rows are implementor-only: a
      *> library-name, the user-defined word of its own set (item 9 of
      *> the types of user-defined words; set 7 of the disjoint sets,
      *> §1985:IV.4.2.2.1.1), is referenced only in COPY ... OF/IN, and
      *> it may be referenced by any program "provided that the
      *> compiling system supports the associated library or other
      *> system and the entities referenced are known to that system"
      *> (§1985:X.1.3.8 p3); which libraries exist and what word names
      *> each is the compiling system's. This test pins WiseOwl's own
      *> choice (docs/CONFORMANCE.md DOC-A.1-40): OF library-name names
      *> a subdirectory of a library place (the working directory
      *> first), and the text is located in it alone. W85PLIB is the
      *> folder beside the test; the outermost program and the program
      *> it contains each COPY W85PLTX OF W85PLIB, and each has its own
      *> LIB-ITEM: OUTER W85PLIB, INNER W85PLIB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PLIBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY W85PLTX OF W85PLIB.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OUTER " LIB-ITEM.
           CALL "W85PLIBI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PLIBI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY W85PLTX IN W85PLIB.
       PROCEDURE DIVISION.
       Q0.
           DISPLAY "INNER " LIB-ITEM.
           EXIT PROGRAM.
       END PROGRAM W85PLIBI.
       END PROGRAM W85PLIBN.
