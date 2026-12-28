- **D-DYNAMIC-LENGTH-PAIRING — neighbouring dynamic-length items correspond one to one, left to right.** This entry speaks for
  COBOL-2014 and COBOL-2023. Two dynamic-length elementary items correspond "if they start at the same relative byte positions
  within their groups" (`§2023:8.5.1.12.2`), and each of them is "considered to be of zero length" (`§2023:8.5.1.12.3`), so items that stand
  side by side all start at one position and the text does not say which of them correspond. Wise Owl COBOL pairs them in the
  order of their descriptions: the first of one group with the first of the other, and so on. When the two groups have
  a different number of dynamic-length items at one position, an item is left without a counterpart and the groups are not
  compatible (COBOL1931).
