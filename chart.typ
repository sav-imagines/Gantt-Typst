#let graph = (filename, hasHeaders: true) => {
  let data = csv(filename)

  if (data.len() <= 0 or (data.len() == 1 and hasHeaders)) {
    return [Data is empty (1st row was #{ if not hasHeaders [not] } assumed to be headers)]
  }
  if hasHeaders {
    data = data.slice(1)
  }

  data = data.map(row => (row.at(0), int(row.at(1).trim()), int(row.at(2).trim())))
  let sorted_data = data.map(item => (item.at(1), item.at(2))).flatten().sorted()

  let minX = sorted_data.first()
  let maxX = sorted_data.last()

  let cell_height = 1.5em

  let empty_cell = rect(stroke: none)
  let width = 0.5em
  let left_end = {
    place(center + horizon, line(angle: 90deg, length: 50% * cell_height, stroke: black + width / 2))
    place(center + horizon, line(start: (50%, 0%), end: (100% + 1pt, 0%), stroke: (paint: black, thickness: width)))
  }
  let middle = place(horizon, line(length: 100%, stroke: (paint: black, thickness: width)))
  let right_end = {
    place(center + horizon, line(
      angle: 90deg,
      length: 50% * cell_height,
      stroke: black + width / 2,
    ))
    place(center + horizon, line(start: (0%, 0%), end: (-50% - 1pt, 0%), stroke: (paint: black, thickness: width)))
  }

  let contents = data.map(row => (
    align(right + horizon, row.at(0)),
    range(minX, row.at(1)).map(_ => empty_cell),
    left_end,
    if (row.at(2) - row.at(1) - 1 > 0) {
      (
        grid.cell(colspan: row.at(2) - row.at(1) - 1, middle),
      )
    },
    // else {
    //   place(center + horizon, line(start: (0%, 0%), end: (100%, 0%), stroke: (paint: black, thickness: width)))
    // },
    right_end,
    range(row.at(2) + 1, maxX + 1).map(_ => empty_cell),
  ))

  let isWide = i => {
    return (calc.rem(i, 5) == 0 and minX + 5 < i and maxX - 5 > i) or i == minX or i == maxX
  }

  grid(
    inset: 0em,
    fill: none,
    rows: range(data.len()).map(_ => cell_height) + (cell_height / 2, cell_height / 2),
    columns: (auto,) + range(minX, maxX + 1).map(_ => 1fr),
    ..(
      contents.flatten()
        + (empty_cell,)
        + range(minX, maxX + 1).map(i => align(center, line(angle: 90deg, length: if isWide(i) { 0.6em } else {
          0.4em
        })))
        + (empty_cell,)
        + range(minX, maxX + 1).map(i => if isWide(i) {
          align(center + bottom, [#i])
        } else { empty_cell })
    )
  )
}

#graph("data.csv")
#graph("data2.csv")
#graph("data3.csv")
