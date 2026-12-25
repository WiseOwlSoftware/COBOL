      *>--- conformance-case
      *> id: property_on_an_elementary_item
      *> rules: [SR-13.18.42.3-3, 2014-SR-13.18.42.2-3,
      *>    2002-SR-13.16.40.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified
      *> only for an elementary item whose name does not require
      *> qualification for uniqueness of reference."
      *> The control of property-on-a-group-item: the same program with
      *> the violation removed (the PROPERTY clause stands in the
      *> elementary item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C123.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C123.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C124.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  X PIC X PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C5C124.
