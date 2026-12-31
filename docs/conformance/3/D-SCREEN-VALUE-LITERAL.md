- **D-SCREEN-VALUE-LITERAL — the VALUE literal of a screen item follows the item's category unless USAGE is written.** "In the
  screen section, literal-1 shall be an alphanumeric literal if usage display is specified or a national literal if usage
  national is specified" (§2023:13.18.63.3 SR15). An item without a USAGE clause has usage display all the same, and then the
  rule would refuse `PIC 99 VALUE 12`, which the general rules of the VALUE clause ask for, and a boolean literal, which
  §2023:13.17.3 SR10 expressly allows. Wise Owl COBOL reads "specified" as written. With a USAGE clause, SR15 applies and a
  numeric literal is refused. Without one, the literal matches the category of the item, as it does in every other section: a
  numeric or boolean literal is accepted for a numeric or boolean item, and an alphanumeric literal for a numeric item is
  refused (COBOL1657). A numeric literal for a numeric-edited item is new in COBOL-2023, here as elsewhere. GnuCOBOL accepts a
  numeric literal for a numeric screen item too.
  <!--maintainers: Pinned by `conformance:cases/13.15@2002-Screen-description-entry/scr-legal-elementary-item-each-sufficient-clause`
  (accepted) and   `conformance:cases/13.16.61@2002-VALUE-CLAUSE/scr-sr-value-numeric-literal-usage-display` (refused). -->
