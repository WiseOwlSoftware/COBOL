- **D-CONSTANT-REPORT-ITEM — a constant may take the length of a report item.** In a constant entry the data-name of `LENGTH
  OF` or `BYTE-LENGTH OF`, "if defined in the report section, shall reference elementary report items" (§2023:13.10.3 SR11,
  §2014:13.10.2 SR11, §2002:13.9.2 SR11). Another rule lets no clause of another section refer to a report item
  (§2023:13.8.6.2.3), and §2023:13.15.3 SR7 permits its name in a few places only, a constant entry not among them. Wise Owl
  COBOL follows the rule written for the constant entry: `01 N CONSTANT AS LENGTH OF REPORT-ITEM` is accepted in any section,
  and N is the length that the item's description gives it. The length is fixed when the program is compiled and nothing of
  the report is read, which is what the general rule guards against.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/13.10-Constant/constant_length_of_a_report_item`. -->
