---
cells: ["`string-sends-fraction`", "§2023:14.9.43.3 SR8", "`--permissive`", "A numeric item with a fraction as a sending operand of STRING: `PIC 9(3)V99`.", "Its digits are sent and no decimal point: 12.34 in `PIC 9(3)V99` is sent as 01234. The last character of a negative value is its digit with the sign, as the item stores it.", "A MOVE to a numeric-edited item, which has the decimal point, and STRING of that item."]
---
