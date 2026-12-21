// XIAO ESP32-C6 + Seeed 24 GHz mmWave presence sensor enclosure, Concept A ("Slab"). Units: mm.
// Board data comes from Seeed's STEP models; header data from KiCad's PinSocket/PinHeader 1x07 models.
// Model z = 0 is the front face (toward the room); +z goes toward the wall. USB-C is at the -x end.
// Print orientation: shell front-face down, lid outer-face down (part="lid" is already flipped).
//
//   openscad -D 'part="shell"' -o shell.stl xiao_mmwave_enclosure.scad
//   part: "assembly" | "section" | "shell" | "lid" | "plate" | "headers"
//   battery_on=false gives the compact (no battery) case:  openscad -D battery_on=false -D 'part="shell"' ...
// Fit knobs if your printer differs: lid_fit (lid tightness), crush (board grip), shelf_drop (stack height).

part = "assembly";
$fn  = 48;

// ---------- Boards (from the STEP files) ----------
pcb     = [20.95, 17.78];  // both boards share this outline
t_x     = 1.25;            // XIAO PCB thickness
t_r     = 1.24;            // radar PCB thickness
usb_w   = 8.94;            // USB-C nose (part beyond the PCB edge): width
usb_h   = 3.21;            //   height; its underside is flush with the XIAO top face
usb_out = 1.53;            //   stick-out past the PCB edge
shield  = [10.6, 12.6, 2.0]; // XIAO RF shield (x, y, height above PCB), centred 2.4 mm from PCB centre toward the far end

// ---------- Headers (KiCad 1x07, 2.54 mm pitch) ----------
pitch    = 2.54;
row_y    = 7.62;           // pin rows at +-0.3" from the board centreline
hdr_body = 2.54;           // male header plastic height
hdr_tail = 3.0;            // male header short side (through the radar PCB, toward the room)
hdr_pin  = 6.0;            // male header long side (into the socket)
sock_tail= 3.1;            // socket tail (through the XIAO PCB, toward the wall)
stack_tot= 16.6;           // MEASURED: top of XIAO USB-C -> tallest part on the radar front (male header tails)
sock_h   = stack_tot - usb_h - t_x - t_r - (hdr_tail - t_r) - hdr_body;  // 6.60, derived (KiCad standard is 8.5)
assert(sock_h > hdr_pin, "socket shorter than the male pin");

// ---------- Fit (Bambu P1S) ----------
clr     = 0.15;            // PCB edges to cradle
lid_clr = 0.2;             // sets the shell's groove span only; keep it so printed shells stay valid
lid_fit = 0.05;            // lid edge to shell wall (test print at 0.2 was 0.6-0.8 mm loose)

// ---------- Shell ----------
battery_on = true;         // false: short case, ends just behind the cradle bulkhead
L       = battery_on ? 86 : 28.3;   // 28.3 = 2 walls + USB gap/stick-out + PCB + clr + 1.6 bulkhead, fused to the end wall
W       = 36;
wall    = 2.0;
front_t = 2.0;
win_t   = 0.8;             // RF window: 4 layers, under 1/8 wavelength in PLA/PETG (Seeed radome guide)
lid_t   = 2.0;
rv      = 6;               // vertical corner radius
ch      = 1.2;             // front perimeter chamfer (prints on the bed)
rf      = 0.8;             // rear edge fillet
groove  = [0.6, 0.4];      // exterior hairline around the window
web     = 0.5;             // end wall left in front of the USB-C; the plug overmold sits in a recess
usb_gap = 0.1;             // USB-C nose face -> inner wall
plug    = [8.9, 3.1];      // through-hole for the plug's metal shell (8.25 x 2.4 nominal)
overmold= [12.6, 7.0];     // outside recess for the plug overmold
rad_gap = 3.5;             // window inner face -> radar PCB front face (male header tails clear the 2 mm wall by 0.5)
fov     = 60;
ant_area= [14, 12];
battery = [50, 20, 10];    // 102050 LiPo
wire_gap= 5.5;             // far cradle stop -> battery: room for the BAT-pad / JST wires leaving between the boards
slide   = 0;               // lid fills the opening; remove it with the fingernail notch

// ---------- Derived layout ----------
xs      = -L/2 + wall;               // inner face of the USB end wall (full thickness)
xU      = xs + usb_gap + usb_out;    // PCB edge, USB end (nose stops 0.1 short of the wall)
xF      = xU + pcb[0];               // PCB edge, far end
xc      = (xU + xF)/2;
z_rf    = win_t + rad_gap;           // radar PCB front face
z_xb    = z_rf + t_r + hdr_body + sock_h; // XIAO PCB underside
z_xt    = z_xb + t_x;                // XIAO PCB top (component side)
z_usb   = z_xt + usb_h/2;            // USB-C nose centre
z_li    = z_xt + usb_h + 1.0;        // lid inner face
D       = z_li + lid_t;              // body depth
bat_x0  = xF + clr + 1.6 + wire_gap;
assert(!battery_on || bat_x0 + battery[0] + 2.0 <= L/2 - wall, "battery does not fit");
assert(battery_on || xF + clr + 1.6 >= L/2 - wall, "bulkhead does not reach the end wall");
assert(z_rf - (hdr_tail - t_r) >= front_t + 0.4, "radar header tails hit the front wall");
echo(str("LAYOUT xc=", xc, " z_rf=", z_rf, " z_xt=", z_xt, " D=", D, " sock_h=", sock_h, " L=", L, " W=", W));

// ---------- Rounded body ----------
module ring(z, r, s=0, h=0.01)
  for (i=[-1,1], j=[-1,1]) translate([i*(L/2 - rv - s), j*(W/2 - rv - s), z]) cylinder(r=r, h=h);
module body() hull() {
  ring(0, rv - ch);
  ring(ch, rv);
  for (i=[-1,1], j=[-1,1]) translate([i*(L/2 - rv), j*(W/2 - rv), D - rf])
    rotate_extrude() translate([rv - rf, 0]) circle(rf);
}
module cavity(z0, z1, o=wall) { r = rv - o; hull() { ring(z0, r); ring(z1, r); } }
module rrect(l, w, r, h) linear_extrude(h) offset(r) square([l - 2*r, w - 2*r], center=true);

// ---------- Window ----------
win_half= ant_area[0]/2 + rad_gap*tan(fov) + 1;
win_x0  = max(xc - win_half, -L/2 + 3.5 + ch);
win_x1  = min(xc + win_half, L/2 - 3.5 - ch);

// ---------- Cradle: plates tied into the walls (no free-standing posts) ----------
// Every feature is a plate fused to a side wall and the front wall along two edges, so nothing tall
// and thin bends across its layer lines. x: a full-width bulkhead behind the far end takes the
// plug-in push; the USB-C nose against the end wall takes the pull. y: corner fins with crush ribs
// (press fit, 0.1 mm interference). z toward the room: shelves under the radar corners.
// z toward the wall: the lid ribs, 0.25 mm above the stack.
// Assembly: drop the stack in straight, USB-C toward the port, press it down onto the shelves.
plate   = 1.6;                       // 4 perimeters at 0.4 mm
y_tip   = pcb[1]/2 + clr;            // fin tip = PCB edge + clearance
y_wall  = W/2 - wall + 0.5;          // 0.5 into the side wall, so fins fuse to it
crush   = [0.35, 0.25];              // crush rib radius, protrusion past the fin tip
shelf_drop = 0.9;                    // test print: stack sat ~0.8-1 mm high, USB-C above the port
module side(s) mirror([0, s > 0 ? 0 : 1, 0]) children();
module fin(x0, x1) {
  translate([x0, y_tip, win_t - 0.01]) cube([x1 - x0, y_wall - y_tip, z_xt - win_t]);
  translate([x0, pcb[1]/2 - 1.4, win_t - 0.01]) cube([x1 - x0, 1.4 + clr + 0.01, z_rf - shelf_drop - win_t]);  // shelf under the radar corner
  translate([(x0 + x1)/2, y_tip - crush[1] + crush[0], z_rf + 0.2]) {
    cylinder(r=crush[0], h=z_xt - z_rf - 0.9);
    translate([0, 0, z_xt - z_rf - 0.9]) cylinder(r1=crush[0], r2=0.05, h=0.5);   // lead-in at the top
  }
}
module cradle() {
  for (s=[-1,1]) side(s) {
    fin(xU, xU + plate);                     // USB-end corners
    fin(xF - plate, xF + clr + 0.01);        // far corners, fused to the bulkhead
  }
  // bulkhead behind both boards, wall to wall, with a notch for wires leaving between the boards
  difference() {
    translate([xF + clr, -y_wall, win_t - 0.01]) cube([plate, 2*y_wall, z_xt + 1.0 - win_t]);
    translate([xF, -4.5, 7]) cube([plate + 1, 9, z_xt]);
  }
}

// ---------- Battery bay (shell ribs) ----------
module battery_bay() {
  for (s=[-1,1]) translate([bat_x0 + 6, s*(battery[1]/2 + 0.3) + (s > 0 ? 0 : -1.2), front_t - 0.01]) cube([battery[0] - 12, 1.2, 6]);
  translate([bat_x0 + battery[0] + 0.3, -battery[1]/2 + 2, front_t - 0.01]) cube([1.2, battery[1] - 4, 6]);
  for (s=[-1,1]) translate([bat_x0 - 1.5, s > 0 ? 5 : -9, front_t - 0.01]) cube([1.2, 4, 4]);   // wire gap in the middle
}

// ---------- Lid snap: V bead on the lid, V groove in the shell ----------
grv     = 0.6;
z_bead  = D - lid_t/2;
lo      = [L - 2*wall, W - 2*wall];          // opening
lid_sz  = [lo[0] - slide - 2*lid_clr, lo[1] - 2*lid_clr];
lid_cx  = slide/2;                            // locked position: pushed to the battery end
bead_x  = [lid_cx - lid_sz[0]/2 + rv, lid_cx + lid_sz[0]/2 - rv];
module vprism(x0, x1, y, d, s) translate([x0, y, z_bead]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
  polygon([[0, -d], [s*d, 0], [0, d]]);
module grooves() for (s=[-1,1]) vprism(bead_x[0] - 0.5, bead_x[1] + 0.5, s*lo[1]/2, grv, s);
nail = [8, 1.0, lid_t + 0.6];        // fingernail notch in the battery-end wall: width, depth into the wall, depth from the rim

// ---------- Shell ----------
module shell() difference() {
  union() {
    difference() {
      body();
      cavity(front_t, D + 1);
      // RF window
      intersection() { cavity(win_t, front_t + 0.01); translate([xc, 0, win_t]) rrect(2*win_half, 2*W, 1, front_t); }
      grooves();
      translate([L/2 - wall - 0.01, -nail[0]/2, D - nail[2]]) cube([nail[1] + 0.01, nail[0], nail[2] + 1]);
    }
    cradle();
    if (battery_on) battery_bay();
  }
  // USB-C: overmold recess outside, plug through-hole in the remaining web
  translate([-L/2 - 0.01, 0, z_usb]) rotate([0, 90, 0]) linear_extrude(wall - web + 0.01)
    offset(3.0) square([overmold[1] - 6.0, overmold[0] - 6.0], center=true);
  translate([-L/2 - 1, 0, z_usb]) rotate([0, 90, 0]) linear_extrude(wall + 2)
    offset(1.4) square([plug[1] - 2.8, plug[0] - 2.8], center=true);
  // hairline window outline
  translate([(win_x0 + win_x1)/2, 0, -0.01]) difference() {
    rrect(win_x1 - win_x0, W - 2*(ch + 3.5), 4, groove[1]);
    translate([0, 0, -1]) rrect(win_x1 - win_x0 - 2*groove[0], W - 2*(ch + 3.5) - 2*groove[0], 4 - groove[0], groove[1] + 2);
  }
}

// ---------- Lid (assembly coords, locked position) ----------
module lid() {
  translate([lid_cx, 0, D - lid_t]) rrect(lo[0] - 2*lid_fit, lo[1] - 2*lid_fit, rv - wall - lid_fit, lid_t);
  for (s=[-1,1]) vprism(bead_x[0], bead_x[1], s*(lo[1]/2 - lid_fit - 0.05), grv + lid_fit + 0.05, s);   // bead fills the groove: V on V, no play
  // stack retainers toward the wall: 0.25 clear of the USB-C and the shield 
  translate([xU + 3.3, -0.8, z_xt + usb_h + 0.25]) cube([2.4, 1.6, z_li - z_xt - usb_h - 0.25 + 0.01]);              // over the USB-C
  translate([xc - 0.5, -0.8, z_xt + shield[2] + 0.25]) cube([7.0, 1.6, z_li - z_xt - shield[2] - 0.25 + 0.01]);       // over the shield
  // battery hold-down ribs, 0.5 clear of the cell
  if (battery_on) for (s=[-1,1]) translate([bat_x0 + 8, s*5 - 0.6, front_t + battery[2] + 0.5]) cube([battery[0] - 16, 1.2, z_li - front_t - battery[2] - 0.5 + 0.01]);
}

// ---------- Header stand-ins (KiCad dimensions) ----------
module headers() for (s=[-1,1]) translate([xc, s*row_y, 0]) {
  color("#222") translate([-pcb[0]/2 + 1.585, -1.27, z_rf + t_r]) cube([17.78, 2.54, hdr_body]);                  // male plastic on the radar back
  color("#e8c020") translate([-pcb[0]/2 + 1.585, -1.27, z_xb - sock_h]) cube([17.78, 2.54, sock_h]);              // socket on the XIAO underside
  color("#c0a060") for (i=[-3:3]) {
    translate([i*pitch - 0.32, -0.32, z_rf + t_r - hdr_tail]) cube([0.64, 0.64, hdr_tail + hdr_body + hdr_pin]);  // male pins
    translate([i*pitch - 0.3, -0.3, z_xb]) cube([0.6, 0.6, sock_tail]);                                          // socket tails through the XIAO
  }
}

// ---------- Output ----------
if (part == "shell") shell();
else if (part == "lid") translate([0, 0, D]) rotate([180, 0, 0]) lid();
else if (part == "headers") headers();
else if (part == "plate") { translate([0, -W/2 - 4, 0]) shell(); translate([0, W/2 + 4, D]) rotate([180, 0, 0]) lid(); }
else if (part == "section") difference() { union() { color("#eeeeea") shell(); color("#d8d8d4") lid(); headers(); } translate([-L, 0, -10]) cube([2*L, W, 60]); }
else { color("#eeeeea") shell(); color("#d8d8d4") lid(); headers(); }
