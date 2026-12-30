// The glob icon: "*?" in Commit Mono, black on white, with a black border.
#set page(width: 32pt, height: 32pt, margin: 0pt, fill: none)
#set text(font: "CommitMono", size: 23pt, fill: black)
#place(dx: 1pt, dy: 1pt, rect(
  width: 30pt,
  height: 30pt,
  radius: 6pt,
  fill: white,
  stroke: 2pt + black,
))
#place(center + horizon, dy: 0.1pt)[\*?]
