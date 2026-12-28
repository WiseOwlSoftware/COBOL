---
heading: "### 3.1 Implementor behavior in Annex A.2 undefined cases"
---
Annex A.2 lists situations whose results the standard leaves undefined, and §2023:4.4 GR2 says that "A COBOL run unit that
allows these situations to happen is a conforming run unit, although the resultant execution is not defined by
standard COBOL". Each entry below states what Wise Owl COBOL does in one of them. Where GnuCOBOL 3.2 gives a result, Wise Owl COBOL gives the same one unless the entry says otherwise. The documented behavior is a promise about THIS compiler, never a statement about
what the standard requires. For the overlapping-operand cases IBM Enterprise COBOL 6.4 calls the result
"unpredictable" (Language Reference, "Overlapping operands") and Micro Focus calls it "undefined"; neither documents
a result, so GnuCOBOL 3.2 (libcob, measured on every case below) is the comparator.
