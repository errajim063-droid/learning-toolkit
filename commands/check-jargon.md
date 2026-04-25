---
allowed-tools: Read
---

# Technical Jargon Detector
Automatically scan any explanation or revision card
for unexplained technical terms.
This is a NOTIFY hook — flag issues but always continue.

## Trigger
Activate automatically every time Claude generates 
an explanation or a revision card.

## Steps
1. Scan the generated text for technical terms
2. For each technical term found, check if it has 
   been explained in simple language nearby
3. If a term is unexplained → flag it with ⚠️
   and suggest a simple one-line definition
4. Continue generating without stopping
5. At the end, show a summary :
   - Terms well explained : [list]
   - Terms needing clarification : [list]
6. Ask : would you like me to explain any flagged term?
