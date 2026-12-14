// Draft. Not published: site.typ does not list it, and `draft: true` keeps it out of the
// listings and feeds. To publish: move the directory to posts/rbpi-case/, set the next
// free monograph number, remove `draft: true` and the draft note, add a summary, and add
//   #post(path("posts/rbpi-case/index.typ")) <rbpi-case>
// at the top of the post list in site.typ.
#import "@preview/thyme:0.6.0": *
#import blog: *

#show: post.with(
  title: [A Case for rbpi],
  subtitle: [Four rods, two fans, one radius: the design of a case for a Raspberry Pi 5 storage node],
  authors: "Basil Feitknecht",
  created: datetime(year: 2026, month: 12, day: 14),
  tags: ("hardware", "cad", "raspberry-pi", "infra"),
  draft: true,
)

#important[Draft. The case is modelled (v7), but not printed yet. Nothing in this post is tested on real parts.]

`rbpi` is one of the two home workers of my Kubernetes cluster. It is a Raspberry Pi 5 with a stack of HATs on top: a PCIe switch, two NVMe drives, and a SATA HAT for four 2.5" drives. No case on the market holds that stack, so I designed one. This post explains the problem, the decisions, and the seven versions it took to get there.

#wide[
  #figure(
    image(
      "hero.webp",
      alt: "Rendered case, front and +X side: acrylic front with the Pi ports, dark printed body, two shrouds at the back",
    ),
    caption: [v7, product render. The front is acrylic, the body is printed PETG. The fans sit behind the two shrouds at the back.],
  )
]

#toc()

= The stack <stack>

The case starts from the parts. From the bottom up:

- A Seeed dual M.2 HAT with two NVMe sticks, each with a copper pin-fin heatsink. It hangs under the Pi.
- The Raspberry Pi 5 with a copper pin-fin cooler.
- A 52Pi B12: a PCIe switch with two FFC outputs. One goes to the M.2 HAT, one to the SATA HAT.
- A Radxa Penta SATA HAT with four 2.5" drive slots, stacked vertically above everything else.

Everything is held by four rods through the Pi mounting holes, with brass standoffs between the boards. The single PCIe lane of the Pi goes through the B12, which limits the link to Gen 2. NVMe and SATA traffic share it. For a home NAS behind a 1 GbE port that is acceptable, and I accept it by design.

Power and cooling add three more things:

- The Penta HAT needs 12 V. A ZY12PDN USB-C PD trigger, set to 12 V fixed, makes it from a USB-C supply. The Penta then feeds the Pi through the 40-pin header.
- Two Noctua NF-A4x20 5 V PWM fans, 40 mm, pull the air.
- Both fans run from the Pi fan header.

= Requirements <requirements>

I wrote the requirements down on the second day, after the first version went wrong:

+ Easy and quick to assemble. The target is 15 minutes, one 5 mm nut driver.
+ Easy to print on a Prusa MK4S, without supports.
+ An acrylic side to see in.
+ A tight fit, so the air goes where the fans want it.
+ One design language: industrial, utilitarian, slightly rounded. One corner radius, not 1 mm here and 1.5 mm there.
+ Parametric: a change is one parameter edit.
+ Model the parts that have no CAD file: the Pi cooler and the NVMe heatsinks.
+ Everything connects through the four rods in the Pi mounting holes.

And one rule that came from version 1: no organic or generative shapes.

= The architecture <architecture>

The final design is simple to describe. The rods carry a base and a lid. All walls slide into grooves between them. The lid clamps them in place.

#wide[
  #figure(
    image(
      "exploded.webp",
      alt: "Exploded view: lid, acrylic side panel, the stack on its rods, the fan duct with two fans, the back frame and the base",
    ),
    caption: [Exploded view. Lid and base on the rods; the acrylic panel, the duct and the back frame slide into grooves between them.],
  )
]

The parts:

#booktab[
  | *Part* | *Make* | *Size (mm)* |
  | --- | --- | --- |
  | Base | print | 73 × 155 × 16.7 |
  | Lid | print | 73 × 155 × 4 |
  | Side panel +X | print | 6.5 × 90.9 × 170 |
  | Fan duct | print | 69 × 58.4 × 170 |
  | Back frame | print | 69 × 5.4 × 170 |
  | Acrylic side (-X) | laser | 87.7 × 170 × 3 |
  | Acrylic front | laser | 66.5 × 170 × 3 |
]

The outside is 73 wide, 155 deep and 187 high. These three numbers are parameters, and every gap inside follows from them. The base is a 10.5 mm plate on four stands. Each rod goes through it with a nut below and a nut on top. The lid sits on a nut under it and has a nut above it in a counterbore, flush with the top. The rods end flush too.

Assembly follows from that. Build the stack on the rods. Put the legs of the rods through the base. Slide in the +X panel, the front, the duct, the acrylic side and the back frame. Drop the lid on: its grooves catch all walls at once. Four nuts on top. No screws in any panel.

= Air <air>

The Pi, the two NVMe sticks and four drives in a small box need air that moves along all of them. The fans sit at the back and pull. Air comes in through slots in the base, the lid and the front, passes the boards and the drives, and leaves through the two shrouds and the fans. The duct flange is the only way out of the case. That is why the case has to be tight, and why the +X side panel has no vents: that side is mostly blocked by the stack anyway.

#wide[
  #figure(
    image(
      "shroud.webp",
      alt: "Side view of the case: the two shrouds with flat sides flush with the case, meeting on one edge, the back frame behind them",
    ),
    caption: [The two shrouds. Their sides are flat and flush with the case sides. They meet on one edge; the V-gap behind it is open to both sides.],
  )
]

Each shroud has two shells. The inner one is a round cone, coaxial with its fan, that tapers at 45° to the fan bore. The outer one spans the full case width, so its sides are flush with the side panels, and only its top and bottom taper. The two mouths share one edge: the top of the lower shroud ends where the bottom of the upper one starts. Every wall is at 45° or less, so the duct prints flange-down without supports.

The fans sit in sleeves at the end of the shrouds. A back frame closes the case: two collars locate the sleeve ends, and a slotted grille covers each fan. Large windows in the back frame, the lid and the base around the shrouds keep the back open.

= Power <power>

The Penta HAT takes 12 V. The case takes USB-C. The ZY12PDN sits in a pocket in the base, and its USB-C receptacle looks out of a tight opening in the base front face. The opening is centred under the inner USB stack of the Pi, so the case front stays in line. The bottom edge of the front panel holds the board down; it needs no screw.

From the board, a 12 V and a ground wire run down to the base floor, up in the narrow gap on the +X side, and into the Molex socket of the Penta from above. Two clips on the inside of the +X panel hold the pair. The wires come from a Molex-to-floppy adapter with the floppy end cut off. The Penta has no backfeed protection, so the build notes say it twice: never use the barrel jack and the Molex together, and never power the Pi from its own USB-C while the HAT feeds it.

= Cables <cables>

The fans took the most rounds. Both run from the Pi fan header, a JST-SH plug with 1.0 mm pitch. The first idea was a PWM Y-splitter. It is bulky, and its plugs need a place to live. The final design has no splitter and no inline plugs. Both fan leads are cut to length and soldered to one JST-SH pigtail, in one heat-shrink splice that lies on the 52Pi HAT.

Only one tach wire is connected. Two tach outputs in parallel give a wrong reading. The Pi firmware spins the fan at boot and starts its fan curve only if the tach shows rotation, so the lower fan is the tach fan.

#wide[
  #figure(
    image(
      "leads.webp",
      alt: "Section view: a fan lead runs from the shroud into the stack, over the Pi, to the heat-shrink splice on the 52Pi HAT",
    ),
    caption: [Section view of the lead route. The leads go from the shroud into the stack, to the splice on the 52Pi HAT, and one lead goes on to the Pi fan header.],
  )
]

The route is modelled. Each lead leaves the back face of its fan through a closed round hole in its sleeve, runs forward in the V-gap between the shrouds, drops through one hole into the lower shroud, and enters the stack through the shroud mouth: over the GPIO extension, under the Penta, to the splice. The holes are closed, so a lead with a plug does not fit through. That is the reason to solder: thread the bare lead first, then join it.

= Seven versions <versions>

The design took seven versions in five days. Each round was feedback on a render, and most of the feedback was about what I did not want.

#booktab[
  | *Version* | *Date* | *What changed* | *Why it went* |
  | --- | --- | --- | --- |
  | v1 | 12-07 | One shell with Voronoi cut-outs on every face | Voronoi with no purpose |
  | v2 | 12-08 | Inner box, edge-bar cage, organic fan arms | Gaps next to the shrouds, unclear assembly, USB-C sticks out |
  | v3 | 12-08 | Parametric rebuild: base and lid on the rods, walls in grooves, two-funnel duct | Open fans, side vents, slits in the funnels, power board out of the front |
  | v4 | 12-08 | Closed fan chamber, base with stands and USB-C, threaded rods cut to length | Side walls around the fans, plain funnels |
  | v5 | 12-09 | Shrouds with fan sleeves, skeleton back frame | Square inner funnels, splitter box between the fans, shrouds meeting on a face |
  | v6 | 12-09 | Round inner cones, shrouds meeting on one edge, modelled cabling | Extra cable lane on +X, large cable slit, large SATA window |
  | v7 | 12-09 to 12-11 | Narrow case, full-width shrouds, leads through the stack, soldered harness | Current |
]

v3 was the turn. Before it, the case was a shape with parts inside. From v3 on, it is the stack with plates on its rods. The later versions mostly removed things: the extra cable lane, the side walls around the fans, the splitter, the slit for the leads.

v7 itself took several rounds. The case became as tight on +X as on -X, 73 mm wide. The outer sizes became whole millimetres, and the gaps follow from them. The front panel moved forward until it cleared the Penta PCB edge, so it needs no slot. Round back openings came and went again; they looked bad, and slotted grilles came back. The last change was in the cooler: the copper corners of the Pi cooler are solid, with an M2.5 thread through them, so the Pi and the 52Pi HAT screw straight into the copper. That removed one level of standoffs.

= One radius, one model <cad>

The case is one parametric SolidCraft design. One corner radius `r` (2.5 mm) applies to every corner in plan view: the plates, the cut-outs and the slot ends. There is one wall thickness, one plate thickness, one groove depth and one fit clearance (0.3 mm). Port cut-outs grow by a margin, so a square port clears the rounded corners.

The parameters do real work. A flex test changes seven of them together, among them an inner side face, the drive height, the shroud wall, the cable diameter and `r`, and the model rebuilds with no error: the duct, the frame and the leads follow. The interference check of every case part, lead and board against every other body gives zero. What is left are overlaps inside the vendor models and the modelled threads in their nuts.

Two parts had no model. The Pi cooler and the NVMe heatsinks are modelled from shop drawings and photos. The cooler has no dimensions on its shop page, so its height is an estimate until I measure it.

The design is also code. A small `uv` tool in the infra repository drives SolidCraft headless, one command at a time, and holds every change as a stage. It writes the print files (3MF, one per part, laid on its print face), the laser cut paths (DXF), a STEP of the case, seven sheets of engineering drawings, and the renders in this post.

= What is open <open>

The case is modelled, not printed. Before the first print:

- Measure the Pi cooler with calipers and set its parameters. Confirm the NVMe heatsink height.
- Test-print one corner of base and panel to check the 0.3 mm clearance on the MK4S.
- Check that a USB-A plug seats fully: the Pi ports sit 2.2 mm behind the front face.
- Check that the USB-C plug of my cable seats in its 0.5 mm recess.
- Check that the finished splice is no thicker than 7 mm and lies flat on the 52Pi HAT.
- Check with a multimeter that the B12 passes the 5 V feed from the Penta to the Pi.

The printed parts come to about 400 cm³, about 510 g of PETG if solid. The base and the duct are mostly solid, so they get low infill.

Later the case goes into a small rack. Lying on its +X side, it is 73 mm high, which fits 2U, and its 187 × 155 footprint fits a 10" rack. Two M3 inserts in the base fix it to a shelf. The rack is not designed yet. That is the next rabbit hole.
