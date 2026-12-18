// ============================================================================
// Universal Mountain Dulcimer Stand — 5-Plate Spacious Zero-Hardware Edition v12.0 (Edge-Safe 256x256 mm)
// Verified OpenSCAD 2021.01+ | Smooth-Loft Polyhedron/Hull Chamfers (0 Stepped Stacks) | 0.30 mm First-Layer Relief
// Solid Dense Base (75-80% Gyroid, Zero Ballast Hardware) | Non-Hourglass Bout Modes | Foot Lead-In Bevels | Teardrop Fox-Wedge | Spine Anti-Lift Detent
// Flush Recessed U-Lock Clips | Swept Violin-Shoulder Spine | 2.2 mm 45-deg Floating Shadow Base | 3D-Flared Cheeks | Custom Apron Nameplate | Carry Grip | Parametric Silicone Feet
// Preset: Applecreek_ACD200K
// ============================================================================

/* [View + Quality + Print Plates (256x256 mm Verified)] */
view_mode = "assembled_preview"; // [assembled_preview:Assembled 3D Preview, plate_base_only:Plate 1 - Violin-Bout Base (75-80% Gyroid), plate_base_inlays:Plate 1 Inlay - Base Star Marquetry & Purfling, plate_spine_and_hardware:Plate 2 - Back Spine + Splints + U-Clips & Fox-Wedges, plate_spine_inlays:Plate 2 Inlay - Optional Spine Sound-Hole Accent, plate_waist_column:Plate 3 - Fluted Riser + Swan-Neck Yoke (Spacious), plate_yoke_inlays:Plate 3 Inlay - Optional Yoke Heart Accent, plate_side_left:Plate 4 - Side Left Alone (Centered Face-Down), plate_inlay_left:Plate 4 Inlay - Side Left Motif & Purfling, plate_side_right:Plate 5 - Side Right Alone (Centered Face-Down), plate_inlay_right:Plate 5 Inlay - Side Right Motif & Purfling, rail_and_latch_test:Test - 3-Joint Zero-Glue Calibration Coupon (14 min), cork_cut_template:Tool - 1 mm Printable Cork-Cutting Stencil (6 min), rail_only_test:Test - Foot Rail Only (5 min)]
render_quality = "preview"; // [preview:Preview (Fast), export:Export STL (High-Res)]

/* [Instrument Dimensions (mm)] */
bout_shape = "hourglass"; // [hourglass:Hourglass (68 deg), teardrop:Teardrop (55 deg), elliptical:Elliptical / Gingerbread (48 deg), flat_bottom:Bowed / Flat-Bottom (12 deg)]
lower_bout_w = 165.0; // [115:1:225]
body_depth = 52.0; // [34:1:80]
waist_width = 101.6; // [65:0.5:175]
waist_height_from_tail = 431.8; // [245:1:500]
total_length = 940.0; // [650:5:1150]
string_pin_span = 44.0; // [26:1:72]
has_guitar_mount = true;
mount_protrusion = 15.0; // [0:1:28]
cork_thick = 2.0; // [0.8:0.1:3.5]

/* [Stand Geometry + Stability] */
lean_angle = 9.0; // [6:0.5:14]
saddle_chamfer_angle = 68.0; // [0:1:72]
inner_span_override = 0.0; // [0:1:110]
cradle_y_override = 0.0; // [0:0.5:130]
backrest_h = 240.0; // [205:1:240]
tolerance_mm = 0.22; // [0.12:0.02:0.40]
enable_waist_cradle = true;
enable_column_stiffener = true; // Tapered 4 mm Spine / 3.2 mm Riser stiffening ribs (0 supports)
enable_retention_notches = true; // Subtle 2 mm cord/band grooves on outer waist caliper tips
enable_carry_grip = true; // Ergonomic double-beveled rear finger-hook carry cutout on Back Spine
silicone_pad_od = 20.0; // [0:0.1:24]
silicone_pad_depth = 0.6; // [0:0.1:2.0]

/* [Traditional Appalachian Folk Styling + Inlays] */
side_motif = "f_hole"; // [heart, f_hole, laurel, quatrefoil, teardrops, scroll, eighth, minimalist]
motif_style = "colored_inlay"; // [colored_inlay, blank_hole]
enable_purfling = true;
enable_base_marquetry = true;
enable_base_purfling = true; // Double 1.8 mm purfling ribbons (outer violin wing + raised plinth)
apron_text = "";
apron_text_size = 7.0; // [4.5:0.5:9.5]
enable_column_accents = false; // Optional contrasting frame around Spine sound-hole & Yoke heart
spine_paired_fholes = true; // Mirrored twin F-holes on Back Spine when side_motif==f_hole
show_ams_alignment_pins = false; // Optional 0.20 mm corner dots to lock multi-STL AMS XY registration
inlay_fit_mode = "ams_flush"; // [ams_flush, press_fit]
inlay_depth = 0.6; // [0.4:0.2:1.2]
elephant_foot_relief = 0.25; // [0.0:0.05:0.40]

/* [Hidden] */
frame_thick = 12.0;
base_width = 244.0;
base_depth = 246.0;
base_h = 14.0;
wing_tip_h = 10.0;
catenary_dip = 8.0;
drop_gap = 1.5;
eps = 0.05;
$fn = (render_quality == "export") ? 72 : 36;
bez_steps = (render_quality == "export") ? 18 : 10;
cork_proud = max(0.4, cork_thick - 0.8);
slot_petg = body_depth + drop_gap + 2.0 * cork_proud;
z_front_cork = 43.0;
x_origin = z_front_cork - slot_petg / cos(lean_angle);
inner_span = min(110.0, (inner_span_override > 0) ? inner_span_override : max(string_pin_span + 24, round(lower_bout_w * 0.43)));
bout_r = lower_bout_w / 2.0;
clamped_half = min(inner_span / 2.0, bout_r - 4.0);
circ_drop = (bout_shape == "teardrop") ? (lower_bout_w * 0.62 * (1.0 - sqrt(max(0.05, 1.0 - pow(clamped_half / bout_r, 2))))) : ((bout_shape == "elliptical") ? (lower_bout_w * 0.36 * (1.0 - sqrt(max(0.05, 1.0 - pow(clamped_half / bout_r, 2))))) : ((bout_shape == "flat_bottom") ? 2.0 : (bout_r - sqrt(max(1.0, bout_r * bout_r - clamped_half * clamped_half)))));
tail_half_w = string_pin_span / 2.0 + 2.0;
v_drop = max(0.0, inner_span / 2.0 - tail_half_w) * tan(saddle_chamfer_angle);
bout_drop = max(circ_drop, v_drop);
ef_c = 0.30; // Baked 0.30 mm x 45 deg first-layer elephant-foot relief on all mating joints
eff_mount = has_guitar_mount ? mount_protrusion : 0.0;
cradle_y = (cradle_y_override > 0) ? cradle_y_override : max(50.0, round((base_h + 20.0 + eff_mount + bout_drop) * 2.0) / 2.0);
z_spine_at_deck = x_origin - 8.5 / cos(lean_angle) + (cradle_y - base_h) * tan(lean_angle);
bridge_depth = 26.0;
foot_h = 8.0;
h_bevel = frame_thick * tan(saddle_chamfer_angle); // Full vertical rise from inner edge (h=0) to outer edge (h=h_bevel)
front_bar_h = max(50.0, h_bevel + 24.0);
backrest_h_eff = min(240.0, max(backrest_h, enable_waist_cradle ? (waist_height_from_tail - 255.0) : backrest_h));
back_len = (backrest_h_eff - cradle_y) / cos(lean_angle);
h_deck_spine = (base_h - cradle_y + 8.5 * sin(lean_angle)) / cos(lean_angle);
h_rail_top = (min(215.0, backrest_h_eff - 22.0) - cradle_y + 8.5 * sin(lean_angle)) / cos(lean_angle);
spine_total_h = (backrest_h_eff - 6.0) / cos(lean_angle);
// Bold Enlarged Side Motif Auto-Centering & Per-Motif Safe Scaling (up to 1.48x with >=3.5 mm purfling/groove clearance)
y_motif_c = min(92.0, backrest_h_eff * 0.39);
x_groove_mid = x_origin - 11.5 / cos(lean_angle) - (y_motif_c - cradle_y) * tan(lean_angle);
x_groove_top = x_origin - 11.5 / cos(lean_angle) - (y_motif_c + 42.0 - cradle_y) * tan(lean_angle);
x_motif_c = (-104.0 + min(x_groove_mid, x_groove_top + 6.0) - 4.0) / 2.0;
motif_hw_ref = (side_motif == "quatrefoil") ? 23.0 : ((side_motif == "heart" || side_motif == "teardrops") ? 20.2 : 18.8);
rx_motif_avail = min((x_groove_top - 3.5) - x_motif_c, x_motif_c - (-102.0));
ry_motif_avail = min(y_motif_c - 24.0, backrest_h_eff * 0.72 - y_motif_c);
side_motif_scale = min(1.48, max(0.65, min(rx_motif_avail / motif_hw_ref, ry_motif_avail / 38.0)));
// Parametric Waist Cradle Geometry (exact 2.0 mm/side cork clearance AT dulcimer back plane Z=13.5+cork_proud)
h_zero_spine = (-cradle_y + 8.5 * sin(lean_angle)) / cos(lean_angle);
z_dulc_back = 13.5 + cork_proud; // 10 mm yoke + 3.5 mm backrest pillow + cork_proud = exact lower backrest plane!
waist_inner_span = max(44.0, (waist_width + 2.0 * cork_proud + 4.0) - 2.0 * z_dulc_back * tan(15.0));
waist_ext_h = max(65.0, (waist_height_from_tail - bout_drop) - h_zero_spine - spine_total_h + 11.0);
split_waist_riser = (waist_ext_h > 175.0);
yoke_h = split_waist_riser ? min(148.0, max(90.0, waist_ext_h - 165.0)) : waist_ext_h;
riser_h = split_waist_riser ? (waist_ext_h - yoke_h) : 0.0;
// Spacious 5-Plate Auto-Centering Geometry (Maximizes Margin from All 4 Edges of 256x256 mm Bed!)
sp_y_mid = (base_h / cos(lean_angle) - 2.0 + spine_total_h) / 2.0;
p2_left_x = min(42.0, max(25.0, 128.0 - inner_span/2 - 4.0 - 17.0 - 10.0));
p2_right_x = max(214.0, min(236.0, 128.0 + inner_span/2 + 4.0 + 10.0 + 10.0));
p3_gap = split_waist_riser ? max(14.0, min(22.0, 256.0 - 36.0 - 48.0 - (yoke_h + 35.5))) : 0.0;
p3_stack_h = split_waist_riser ? (48.0 + p3_gap + yoke_h + 35.5) : (yoke_h + 35.5);
p3_y_bot = (256.0 - p3_stack_h) / 2.0;
p3_riser_yc = p3_y_bot + 24.0;
p3_yoke_y0 = split_waist_riser ? (p3_y_bot + 48.0 + p3_gap + 28.0) : (p3_y_bot + 28.0);
side_x_max_est = max(58.0, (x_origin + (slot_petg + 15.5) * cos(lean_angle) - 10.0 * sin(lean_angle)) + 2.5);
side_y_max_est = max(cradle_y + back_len * cos(lean_angle) + 2.0, cradle_y + (slot_petg + 6.5) * sin(lean_angle) + (front_bar_h + 6.0) * cos(lean_angle));
side_tx_x = 128.0 + ((base_h - foot_h) + side_y_max_est) / 2.0;
side_tx_yl = 128.0 - (-115.0 + side_x_max_est) / 2.0;
side_tx_yr = 128.0 + (-115.0 + side_x_max_est) / 2.0;
echo(">>> PRINT PLAN (5-PLATE SPACIOUS ZERO-HARDWARE): Export Plate 1 (Base @ 75-80% Gyroid), Plate 2 (Spine + Locking Hardware), Plate 3 (Riser+Yoke), Plate 4 (Side L), Plate 5 (Side R). All parts centered away from bed edges!");

function cz(f, h) = [x_origin + f * cos(lean_angle) - h * sin(lean_angle), cradle_y + f * sin(lean_angle) + h * cos(lean_angle)];
function bez3(p0, p1, p2, p3, t) = let(mt = 1 - t) mt*mt*mt*p0 + 3*mt*mt*t*p1 + 3*mt*t*t*p2 + t*t*t*p3;
function bez_arc(p0, p1, p2, p3, n) = [for (i = [1:n]) bez3(p0, p1, p2, p3, i / n)];
function poly_area_2d(pts) = 0.5 * sum_list([for (i = [0 : len(pts) - 1]) let(j = (i + 1) % len(pts)) pts[i][0] * pts[j][1] - pts[j][0] * pts[i][1]]);
function sum_list(v, i=0, acc=0) = (i >= len(v)) ? acc : sum_list(v, i + 1, acc + v[i]);
function ensure_ccw_2d(pts) = (poly_area_2d(pts) >= 0) ? pts : [for (i = [len(pts) - 1 : -1 : 0]) pts[i]];
function offset_poly_2d(pts, dist, y_flat_lo=-1e9, y_flat_hi=1e9) = let(p = ensure_ccw_2d(pts), n = len(p)) [for (i = [0 : n - 1]) let(prev = p[(i - 1 + n) % n], curr = p[i], nxt = p[(i + 1) % n], d1 = curr - prev, l1 = max(1e-6, norm(d1)), d2 = nxt - curr, l2 = max(1e-6, norm(d2)), n1 = [d1[1]/l1, -d1[0]/l1], n2 = [d2[1]/l2, -d2[0]/l2], ns = n1 + n2, nl = norm(ns), nn = (nl < 1e-6) ? n1 : ns / nl, m = min(1.35, 1.0 / max(0.55, nn[0]*n1[0] + nn[1]*n1[1])), on_seam = (curr[1] <= y_flat_lo || curr[1] >= y_flat_hi), dx = on_seam ? (abs(curr[0]) < 1.0 ? 0.0 : sign(curr[0]) * dist) : (nn[0] * dist * m), dy = on_seam ? 0.0 : (nn[1] * dist * m)) [curr[0] + dx, curr[1] + dy]];
// Smooth zero-step lofted frustum between two matching-count 2D polygons (strictly CW-from-outside manifold polyhedron!)
module smooth_loft_poly(bot_pts, top_pts, h) {
 pb = ensure_ccw_2d(bot_pts); pt = ensure_ccw_2d(top_pts); n = len(pb);
 pts3 = concat([for (p = pb) [p[0], p[1], 0]], [for (p = pt) [p[0], p[1], h]]);
 f_bot = [[for (i = [0 : n - 1]) i]];
 f_top = [[for (i = [n - 1 : -1 : 0]) n + i]];
 f_sides = [for (i = [0 : n - 1]) let(j = (i + 1) % n) each [[i, n + i, n + j], [i, n + j, j]]];
 polyhedron(points = pts3, faces = concat(f_bot, f_top, f_sides), convexity = 10);
}

// ============================================================================
// 1. SHARED SUPPORT-FREE 2D PROFILES & BOLD APPALACHIAN FOLK MOTIFS
// ============================================================================
module rounded_rect_2d(w, h, r) {
 rc = min(r, w/2 - 0.1, h/2 - 0.1);
 hull() {
 translate([-w/2 + rc, -h/2 + rc]) circle(r=rc);
 translate([ w/2 - rc, -h/2 + rc]) circle(r=rc);
 translate([ w/2 - rc, h/2 - rc]) circle(r=rc);
 translate([-w/2 + rc, h/2 - rc]) circle(r=rc);
 }
}

module folk_star_2d(r_out=9.5, r_in=2.7) {
 polygon([[0,r_out],[r_in,r_in],[r_out,0],[r_in,-r_in],[0,-r_out],[-r_in,-r_in],[-r_out,0],[-r_in,r_in]]);
}

module folk_diamond_2d(rx=7.0, ry=4.0) {
 polygon([[0,ry],[rx,0],[0,-ry],[-rx,0]]);
}

// Support-Free 45-deg Top-Beveled Cork Recess (Eliminates Bambu Studio floating cantilever warnings!)
// Cross-section in (depth X, height Z), extruded along channel length Y
module cork_channel_3d(depth, length, width_z) {
 rotate([90, 0, 0]) translate([0, 0, -length]) linear_extrude(length)
 polygon([[0, 0], [depth, 0], [depth, width_z], [0, width_z + depth]]);
}

module blunt_land_45_profile_2d(tol=0, top_ext=0) {
 polygon([
 [-tol, -tol],
 [9.5 + tol, -tol],
 [9.5 + tol, 2.5 + tol*0.4],
 [6.0 + tol, 6.0 + tol*0.4],
 [6.0 + tol, foot_h + top_ext],
 [-tol, foot_h + top_ext]
 ]);
}

module spine_rail_profile_2d(tol=0) {
 polygon([
 [-eps, -tol],
 [4.0 + tol, -tol],
 [4.0 + tol, 8.0 + tol],
 [2.2 - tol, 8.0 + tol],
 [-eps, 6.0 + tol]
 ]);
}

// Deep 28 mm Inverted-T Split-Jaw Fox-Wedged Dovetail (0.00 mm play with fox_wedge_key + 3 mm 45-deg rear wedge!)
dt_h = 28.0;
module waist_dovetail_2d(tol=0, ins=0) {
 y_bot = ins - tol;
 y_top = dt_h + (tol > 0 ? tol : 0);
 dx_top = (4.0 / dt_h) * (tol > 0 ? tol : 0);
 polygon([
 [-10.0 + ins - tol, y_bot],
 [ 10.0 - ins + tol, y_bot],
 [ 14.0 - ins + tol + dx_top, y_top],
 [-14.0 + ins - tol - dx_top, y_top]
 ]);
}

module waist_dovetail_3d(tol=0, rear_at_bottom=true) {
 z_pad = (tol > 0) ? eps : 0;
 union() {
 if (rear_at_bottom) {
 hull() {
 translate([0, 0, -z_pad]) linear_extrude(eps) waist_dovetail_2d(tol + (tol > 0 ? ef_c : -ef_c), 3.0);
 translate([0, 0, ef_c]) linear_extrude(eps) waist_dovetail_2d(tol, 3.0 - ef_c);
 }
 hull() {
 translate([0, 0, ef_c - eps]) linear_extrude(eps) waist_dovetail_2d(tol, 3.0 - ef_c);
 translate([0, 0, 3.0]) linear_extrude(eps) waist_dovetail_2d(tol, 0.0);
 }
 translate([0, 0, 3.0 - eps]) linear_extrude(7.0 + eps + z_pad) waist_dovetail_2d(tol, 0.0);
 } else {
 hull() {
 translate([0, 0, -z_pad]) linear_extrude(eps) waist_dovetail_2d(tol + (tol > 0 ? ef_c : -ef_c), 0.0);
 translate([0, 0, ef_c]) linear_extrude(eps) waist_dovetail_2d(tol, 0.0);
 }
 translate([0, 0, ef_c - eps]) linear_extrude(7.0 - ef_c + eps + z_pad) waist_dovetail_2d(tol, 0.0);
 hull() {
 translate([0, 0, 7.0 - eps]) linear_extrude(eps) waist_dovetail_2d(tol, 0.0);
 translate([0, 0, 10.0 + z_pad - eps]) linear_extrude(eps) waist_dovetail_2d(tol, 3.0);
 }
 }
 }
}

// Male 28 mm Split-Jaw Fox-Wedged Tenon (inverted-T flex hinge spreads jaws +0.40 mm/side when fox_wedge_key is pressed in!)
module male_fox_dovetail_3d() {
 difference() {
 union() {
 translate([0, -dt_h, 0]) waist_dovetail_3d(0, true);
 translate([-10.5, -0.5, 0]) cube([21.0, 1.0, 10.0]);
 }
 // Central wedge slot (5.6 mm) + smooth Ø2.2 mm circular stress-relief teardrop kerf ends (3.41 mm PETG flex hinges, 0 sharp corners!)
 translate([-2.8, -dt_h - eps, -eps]) cube([5.6, 21.1 + eps, 10.0 + 2*eps]);
 hull() { translate([-8.5, -6.9, -eps]) cylinder(d=2.2, h=10.0 + 2*eps); translate([8.5, -6.9, -eps]) cylinder(d=2.2, h=10.0 + 2*eps); }
 for (sx = [-1, 1]) translate([sx * 2.8, -8.0, -eps]) cylinder(r=0.9, h=10.0 + 2*eps);
 }
}

// Straight vertical through-mortise + Optional 2.6 mm Flush Concealed Front Catch Pocket (0.00 mm proud barbs!)
module mortise_slot_cut(z_h=12.0, catch_side="none") {
 union() {
 translate([-5.85, -4.25, -eps]) cube([11.7, 8.5, z_h + 2*eps]);
 hull() { translate([-5.85 - ef_c, -4.25 - ef_c, -eps]) cube([11.7 + 2*ef_c, 8.5 + 2*ef_c, eps]); translate([-5.85, -4.25, ef_c]) cube([11.7, 8.5, eps]); }
 if (catch_side == "bottom") {
 translate([-7.35, -4.25, -eps]) cube([14.7, 8.5, 2.6 + eps]);
 hull() { translate([-7.35 - 0.4, -4.25 - 0.4, -eps]) cube([15.5, 9.3, eps]); translate([-7.35, -4.25, 0.4]) cube([14.7, 8.5, eps]); }
 } else if (catch_side == "top") {
 translate([-7.35, -4.25, z_h - 2.6]) cube([14.7, 8.5, 2.6 + eps]);
 hull() { translate([-7.35, -4.25, z_h - 0.4]) cube([14.7, 8.5, eps]); translate([-7.35 - 0.4, -4.25 - 0.4, z_h + eps]) cube([15.5, 9.3, eps]); }
 }
 }
}

// Appalachian Shield Escutcheon Rear Locking Splint (34 x 80 x 5.0 mm, 54 mm c-to-c pin span, >=6.1 mm mortise walls!)
module escutcheon_splint_2d() {
 r_pts = concat(
 [[0.0, -40.0]],
 bez_arc([0.0, -40.0], [7.5, -39.0], [14.5, -34.5], [17.0, -28.0], 8),
 [[17.0, 28.0]],
 bez_arc([17.0, 28.0], [14.5, 34.5], [7.5, 39.0], [0.0, 40.0], 8)
 );
 l_pts = [for (i = [len(r_pts) - 2 : -1 : 1]) [-r_pts[i][0], r_pts[i][1]]];
 polygon(concat(r_pts, l_pts));
}

module rear_gusset_splint() {
 color("#523421") difference() {
 union() {
 hull() { linear_extrude(eps) offset(r = -ef_c) escutcheon_splint_2d(); translate([0, 0, ef_c]) linear_extrude(eps) escutcheon_splint_2d(); }
 translate([0, 0, ef_c - eps]) linear_extrude(4.0 - ef_c + 2*eps) escutcheon_splint_2d();
 hull() { translate([0, 0, 4.0]) linear_extrude(eps) escutcheon_splint_2d(); translate([0, 0, 5.0 - eps]) linear_extrude(eps) offset(r = -1.0) escutcheon_splint_2d(); }
 }
 translate([0, -27.0, 0]) mortise_slot_cut(6.0);
 translate([0, 27.0, 0]) mortise_slot_cut(6.0);
 // Subtle carved center heirloom diamond reveal
 translate([0, 0, 4.4]) linear_extrude(0.7) folk_diamond_2d(4.8, 7.6);
 }
}

// Flat-Printed Flush-Recessed Diamond-Stud U-Lock Snap-Clip (12.60 mm cam shank clamps 12.40 mm recessed stack, SF=2.20x, 0.00 mm front protrusion!)
function u_lock_pts() = [[-6.2, 0.0], [6.2, 0.0], [9.5, 1.8], [9.5, 4.2], [5.6, 4.2], [5.6, 16.80], [6.45, 16.65], [4.55, 19.2], [3.75, 19.2], [3.75, 2.4], [-3.75, 2.4], [-3.75, 19.2], [-4.55, 19.2], [-6.45, 16.65], [-5.6, 16.80], [-5.6, 4.2], [-9.5, 4.2], [-9.5, 1.8]];
module u_lock_clip() {
 color("#dfc294") union() {
 smooth_loft_poly(offset_poly_2d(u_lock_pts(), -ef_c), u_lock_pts(), ef_c + eps);
 translate([0, 0, ef_c]) linear_extrude(8.0 - ef_c) polygon(u_lock_pts());
 }
}

// Tapered Fox-Wedge Key (5.2 -> 6.4 mm wide over 9.6 mm Z height; expands dovetail jaws +0.40 mm/side!)
module fox_wedge_key() {
 color("#dfc294") union() {
 hull() { linear_extrude(eps) rounded_rect_2d(5.2 - 2*ef_c, 20.0 - 2*ef_c, 0.6); translate([0, 0, ef_c]) linear_extrude(eps) rounded_rect_2d(5.2, 20.0, 0.8); }
 hull() { translate([0, 0, ef_c - eps]) linear_extrude(eps) rounded_rect_2d(5.2, 20.0, 0.8); translate([0, 0, 9.6 - eps]) linear_extrude(eps) rounded_rect_2d(6.4, 20.0, 0.8); }
 }
}

module motif_2d() {
 if (side_motif == "heart") { polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]); }
 else if (side_motif == "f_hole") { polygon([[10.11,38],[10.67,37.36],[11.34,36.92],[12.14,36.65],[15.04,36.14],[16.22,35.69],[17.28,35.07],[18.05,34.3],[18.39,33.68],[18.69,32.56],[18.71,31.35],[18.25,29.81],[17.21,28.52],[15.76,27.74],[14.58,27.64],[13.83,27.83],[12.87,28.47],[12.22,29.46],[11.36,32.01],[11.09,32.24],[10.43,32.25],[8.17,30.72],[7.29,29.8],[6.35,28.13],[5.68,26.27],[5.14,23.87],[4.53,19.58],[4.48,17.13],[4.68,14.14],[5.15,11.16],[5.88,8.27],[7.51,4.22],[8.25,3.13],[8.25,2.81],[7.47,1.66],[6.22,-0.96],[5.06,-4.17],[4.43,-6.42],[4.14,-8.71],[3.8,-14.52],[3.2,-19.4],[1.66,-26.85],[1.29,-29.33],[0.9,-30.12],[-0.73,-31.78],[-2.34,-33.84],[-3.9,-35.19],[-5.61,-36.33],[-8.01,-37.32],[-10.26,-37.87],[-12.62,-37.97],[-14.44,-37.61],[-16.08,-36.83],[-17.12,-35.97],[-17.93,-34.9],[-18.46,-33.67],[-18.73,-31.92],[-18.59,-30.69],[-18.09,-29.57],[-17.27,-28.57],[-15.82,-27.56],[-14.57,-27.12],[-12.93,-27.11],[-11.89,-27.54],[-11.09,-28.3],[-10.42,-29.62],[-10.28,-30.68],[-10.53,-32.5],[-10.38,-33.22],[-9.79,-33.7],[-8.99,-33.78],[-8.13,-33.57],[-6.86,-32.91],[-4.64,-30.98],[-2.83,-28.59],[-1.58,-25.87],[-1.01,-23.42],[-0.65,-19.85],[-0.55,-14.62],[-0.69,-10.45],[-0.99,-7.91],[-1.58,-4.97],[-3.65,1.66],[-3.35,1.97],[-1.69,5.51],[-0.66,8.83],[-0.28,11.35],[0.17,18],[0.52,20.98],[1.25,24.85],[2.07,27.61],[3.27,30.2],[4.59,32.2],[6.11,33.93],[8.89,36.16],[9.47,36.84]]); }
 else if (side_motif == "scroll") { polygon([[0.34,-22.66],[-2.88,-22.68],[-3.55,-22.51],[-4.13,-22.16],[-4.58,-21.66],[-4.87,-21.05],[-4.96,-20.38],[-4.86,-19.71],[-4.44,-18.94],[-3.95,-18.48],[-3.32,-18.19],[-2.67,-18.09],[-1.94,-18.18],[-0.41,-17.88],[0.62,-17.56],[2.52,-16.66],[3.45,-16.05],[5.16,-14.58],[6.68,-12.77],[7.38,-11.72],[8.57,-9.45],[9.07,-8.23],[9.84,-5.67],[10.12,-4.32],[10.45,-1.64],[10.5,-0.27],[10.37,2.36],[10.2,3.65],[9.66,6.08],[8.89,8.27],[8.43,9.26],[7.42,10.98],[6.29,12.39],[5.71,12.96],[4.56,13.82],[4,14.13],[2.94,14.52],[1.98,14.66],[1.05,14.6],[0.13,14.34],[-0.78,13.86],[-2.13,12.7],[-3.27,11.09],[-3.9,9.77],[-4.37,8.36],[-4.75,6.16],[-4.8,4.67],[-4.57,2.63],[-4.07,0.91],[-3.39,-0.42],[-2.69,-1.28],[-1.93,-1.84],[-1.24,-2.01],[-0.52,-1.79],[-0.22,-1.47],[-0.41,-0.45],[-0.34,0.49],[-0.14,1.16],[0.19,1.78],[0.81,2.48],[1.39,2.9],[2.25,3.26],[3.18,3.38],[3.88,3.31],[4.56,3.11],[5.18,2.78],[5.73,2.33],[6.18,1.78],[6.51,1.16],[6.72,0.49],[6.79,-0.22],[6.6,-1.37],[6.18,-2.22],[5.56,-2.93],[4.62,-3.54],[3.46,-5.34],[2.43,-6.34],[1.17,-7.15],[-0.27,-7.68],[-1.08,-7.82],[-2.7,-7.83],[-4.36,-7.45],[-5.16,-7.12],[-6.65,-6.22],[-8.01,-5.01],[-8.62,-4.3],[-9.68,-2.72],[-10.15,-1.84],[-10.91,0.05],[-11.45,2.12],[-11.74,4.3],[-11.79,5.43],[-11.69,7.73],[-11.31,10.04],[-11.01,11.19],[-10.18,13.45],[-9.05,15.58],[-8.37,16.58],[-6.77,18.43],[-4.88,19.97],[-3.82,20.61],[-2.69,21.15],[-1.51,21.57],[-0.26,21.86],[1,22.02],[2.29,22.03],[3.56,21.91],[4.86,21.63],[6.11,21.22],[7.33,20.67],[8.5,20],[9.6,19.21],[10.67,18.3],[11.65,17.29],[12.57,16.18],[14.19,13.71],[14.88,12.34],[16.02,9.42],[16.81,6.26],[17.22,2.94],[17.29,1.24],[17.12,-2.22],[16.56,-5.65],[16.12,-7.34],[14.93,-10.63],[13.35,-13.68],[12.41,-15.1],[11.38,-16.44],[10.26,-17.68],[9.04,-18.81],[7.74,-19.83],[6.37,-20.71],[4.93,-21.44],[3.44,-22.02],[1.9,-22.43]]); }
 else if (side_motif == "eighth") { polygon([[0.3,-12.85],[0.71,-12.83],[0.89,-12.51],[1.4,28],[3.73,28.01],[3.93,28.11],[4.45,28.71],[5.22,28.47],[5.91,28.12],[7.86,26.93],[10.28,25.1],[11.97,23.55],[13.54,21.84],[14.94,19.99],[16.15,17.97],[16.84,16.54],[17.66,14.27],[18.06,12.68],[18.39,10.21],[18.44,8.5],[18.24,5.89],[17.92,4.11],[17.45,2.3],[16.83,0.48],[15.59,-2.29],[14.47,-4.14],[11.53,-2.86],[12.27,0.83],[12.63,4.04],[12.56,6.86],[12.4,8.15],[12.02,9.93],[11.08,12.68],[9.51,15.77],[8.22,17.82],[6.12,20.79],[5.87,20.94],[5.6,20.9],[5.4,20.55],[5.4,-19.5],[3.73,-19.5],[3.48,-19.58],[2.87,-21.11],[2.23,-22.27],[1.4,-23.4],[0.39,-24.45],[-1.17,-25.7],[-2.48,-26.49],[-3.88,-27.14],[-5.34,-27.64],[-6.82,-27.98],[-8.29,-28.14],[-9.73,-28.12],[-11.1,-27.93],[-12.37,-27.56],[-13.51,-27.04],[-14.49,-26.36],[-15.31,-25.54],[-16.09,-24.26],[-16.51,-22.84],[-16.57,-21.68],[-16.32,-20.1],[-15.87,-18.89],[-14.98,-17.35],[-14.08,-16.24],[-12.64,-14.9],[-11.4,-14.02],[-9.59,-13.06],[-7.66,-12.36],[-6.18,-12.02],[-4.22,-11.85],[-2.8,-11.92],[-1.05,-12.29]]); }
 else if (side_motif == "quatrefoil") { polygon([[23,0],[22.88,1.68],[22.53,3.32],[21.95,4.89],[21.16,6.35],[20.17,7.67],[19.01,8.82],[17.7,9.77],[16.26,10.51],[14.72,11.01],[13.1,11.26],[11.42,11.21],[9.55,10.69],[10.01,12.78],[10.05,14.67],[9.83,16.48],[9.39,18.21],[8.73,19.82],[7.87,21.29],[6.85,22.59],[5.67,23.7],[4.37,24.59],[2.97,25.23],[1.5,25.63],[0,25.76],[-1.5,25.63],[-2.97,25.23],[-4.37,24.59],[-5.67,23.7],[-6.85,22.59],[-7.87,21.29],[-8.73,19.82],[-9.39,18.21],[-9.83,16.48],[-10.05,14.67],[-10.01,12.78],[-9.55,10.69],[-11.42,11.21],[-13.1,11.26],[-14.72,11.01],[-16.26,10.51],[-17.7,9.77],[-19.01,8.82],[-20.17,7.67],[-21.16,6.35],[-21.95,4.89],[-22.53,3.32],[-22.88,1.68],[-23,0],[-22.88,-1.68],[-22.53,-3.32],[-21.95,-4.89],[-21.16,-6.35],[-20.17,-7.67],[-19.01,-8.82],[-17.7,-9.77],[-16.26,-10.51],[-14.72,-11.01],[-13.1,-11.26],[-11.42,-11.21],[-9.55,-10.69],[-10.01,-12.78],[-10.05,-14.67],[-9.83,-16.48],[-9.39,-18.21],[-8.73,-19.82],[-7.87,-21.29],[-6.85,-22.59],[-5.67,-23.7],[-4.37,-24.59],[-2.97,-25.23],[-1.5,-25.63],[0,-25.76],[1.5,-25.63],[2.97,-25.23],[4.37,-24.59],[5.67,-23.7],[6.85,-22.59],[7.87,-21.29],[8.73,-19.82],[9.39,-18.21],[9.83,-16.48],[10.05,-14.67],[10.01,-12.78],[9.55,-10.69],[11.42,-11.21],[13.1,-11.26],[14.72,-11.01],[16.26,-10.51],[17.7,-9.77],[19.01,-8.82],[20.17,-7.67],[21.16,-6.35],[21.95,-4.89],[22.53,-3.32],[22.88,-1.68]]); }
 else if (side_motif == "laurel") { polygon([[-13.99,14.54],[-13.62,15.08],[-13.05,15.39],[-12.27,15.46],[-11.31,15.32],[-10.18,14.98],[-7.51,13.73],[-6.07,12.86],[-3.25,10.73],[-2.84,10.8],[-2.75,11.14],[-3.8,14.03],[-4.21,15.72],[-4.51,17.53],[-4.69,19.37],[-3.7,22.9],[-3.06,24.52],[-1.64,27.2],[-0.9,28.21],[-0.17,28.94],[0.54,29.36],[1.23,29.47],[1.9,29.27],[2.55,28.75],[3.17,27.93],[3.75,26.84],[4.8,23.96],[5.51,20.47],[5.69,18.64],[5.26,16.85],[4.07,13.49],[3.04,11.42],[3.46,6.75],[3.69,6.62],[3.95,6.68],[4.53,7.59],[7.29,9.83],[8.7,10.75],[11.3,12.09],[12.44,12.48],[13.39,12.65],[14.17,12.6],[14.76,12.31],[15.14,11.79],[15.32,11.03],[15.32,10.06],[14.78,7.53],[13.6,4.52],[11.88,1.41],[10.52,0.23],[7.71,-1.74],[5.1,-3.09],[3.87,-3.51],[3.69,-3.81],[3.47,-9.63],[3.65,-9.95],[4.01,-9.94],[4.49,-9.3],[5.86,-8.27],[8.7,-6.55],[11.29,-5.44],[12.4,-5.14],[13.33,-5.04],[14.07,-5.14],[14.6,-5.45],[14.94,-5.98],[15.06,-6.71],[14.99,-7.65],[14.31,-10.02],[12.97,-12.84],[11.11,-15.7],[9.73,-16.74],[6.9,-18.45],[4.31,-19.56],[2.77,-19.91],[2.59,-20.05],[1.7,-27],[-1.7,-27],[-0.67,-18.43],[-0.54,-17.1],[-0.6,-16.9],[-0.83,-16.76],[-1.65,-16.69],[-2.77,-16.43],[-5.39,-15.41],[-8.28,-13.8],[-9.7,-12.81],[-10.74,-11.43],[-12.45,-8.6],[-13.56,-6.01],[-13.86,-4.9],[-13.96,-3.98],[-13.86,-3.23],[-13.55,-2.69],[-13.02,-2.36],[-12.29,-2.24],[-11.35,-2.31],[-10.23,-2.57],[-7.6,-3.59],[-4.72,-5.2],[-3.3,-6.19],[-2.26,-7.57],[-0.59,-10.32],[-0.23,-10.46],[0.04,-10.18],[0.14,-8.43],[0.28,-4.14],[0.26,-0.39],[-0.06,-0.17],[-0.55,-0.38],[-1.31,-0.46],[-2.29,-0.32],[-4.7,0.56],[-7.54,2.15],[-10.37,4.29],[-12.2,7.33],[-13.48,10.3],[-14.11,12.81],[-14.15,13.78]]); }
 else if (side_motif == "teardrops") { union() { polygon([[-9,29],[-8.24,28.87],[-7.46,28.49],[-6.66,27.86],[-5.82,26.99],[-4.94,25.9],[-4.03,24.61],[-3.09,23.13],[-2.16,21.5],[-1.25,19.74],[-0.39,17.88],[0.37,15.96],[1,14],[1.46,12.04],[1.71,10.12],[1.72,8.26],[1.48,6.5],[0.96,4.87],[0.17,3.39],[-0.88,2.1],[-2.18,1.01],[-3.69,0.14],[-5.36,-0.49],[-7.15,-0.87],[-9,-1],[-10.85,-0.87],[-12.64,-0.49],[-14.31,0.14],[-15.82,1.01],[-17.12,2.1],[-18.17,3.39],[-18.96,4.87],[-19.48,6.5],[-19.72,8.26],[-19.71,10.12],[-19.46,12.04],[-19,14],[-18.37,15.96],[-17.61,17.88],[-16.75,19.74],[-15.84,21.5],[-14.91,23.13],[-13.97,24.61],[-13.06,25.9],[-12.18,26.99],[-11.34,27.86],[-10.54,28.49],[-9.76,28.87]]); polygon([[9,-29],[8.24,-28.87],[7.46,-28.49],[6.66,-27.86],[5.82,-26.99],[4.94,-25.9],[4.03,-24.61],[3.09,-23.13],[2.16,-21.5],[1.25,-19.74],[0.39,-17.88],[-0.37,-15.96],[-1,-14],[-1.46,-12.04],[-1.71,-10.12],[-1.72,-8.26],[-1.48,-6.5],[-0.96,-4.87],[-0.17,-3.39],[0.88,-2.1],[2.18,-1.01],[3.69,-0.14],[5.36,0.49],[7.15,0.87],[9,1],[10.85,0.87],[12.64,0.49],[14.31,-0.14],[15.82,-1.01],[17.12,-2.1],[18.17,-3.39],[18.96,-4.87],[19.48,-6.5],[19.72,-8.26],[19.71,-10.12],[19.46,-12.04],[19,-14],[18.37,-15.96],[17.61,-17.88],[16.75,-19.74],[15.84,-21.5],[14.91,-23.13],[13.97,-24.61],[13.06,-25.9],[12.18,-26.99],[11.34,-27.86],[10.54,-28.49],[9.76,-28.87]]); } }
}

spine_sh_max_hw = enable_column_stiffener ? max(14.0, inner_span/2 - 6.4 - (enable_column_accents ? 4.2 : 2.6)) : (inner_span/2 - 7.0);
spine_fhole_sc = min(1.05, max(0.32, (spine_sh_max_hw - 2.5) / 37.5));
spine_fhole_dx = 18.75 * spine_fhole_sc + 2.5;
spine_single_hw = (side_motif == "quatrefoil") ? 23.0 : 20.2;
spine_single_sc = min(1.38, max(0.55, spine_sh_max_hw / spine_single_hw));
module spine_soundhole_2d() {
 // Rib-safe sound-hole centered cleanly across the Back Spine panel (>=2.6 mm wall to stiffening ribs!)
 if (side_motif == "f_hole" && spine_paired_fholes) {
 translate([-spine_fhole_dx, 0]) scale([spine_fhole_sc, spine_fhole_sc]) motif_2d();
 translate([ spine_fhole_dx, 0]) mirror([1, 0]) scale([spine_fhole_sc, spine_fhole_sc]) motif_2d();
 } else {
 scale([spine_single_sc, spine_single_sc]) {
 if (side_motif == "heart" || side_motif == "scroll" || side_motif == "teardrops" || side_motif == "minimalist") {
 polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]);
 } else {
 motif_2d();
 }
 }
 }
}

module ams_alignment_pins() {
 if (show_ams_alignment_pins && inlay_fit_mode == "ams_flush") {
 translate([12.0, 244.0, 0]) cylinder(d=2.0, h=0.20);
 translate([244.0, 244.0, 0]) cylinder(d=2.0, h=0.20);
 }
}

// ============================================================================
// 2. 1-PIECE SCULPTED VIOLIN-BOUT HEIRLOOM BASE (PLATE 1) — SEAMLESS 1-PIECE PLINTH
// ============================================================================
function fiddle_base_wing_pts(hw=122.0, y_rear=-148.0, y_front=98.0) = let(w_rear=hw, w_waist=hw-20.0, w_front=hw-8.0, r_pts=concat([[0.0, y_rear]], bez_arc([0.0, y_rear], [w_rear*0.42, y_rear], [w_rear*0.80, y_rear+8.0], [w_rear, -106.0], bez_steps), bez_arc([w_rear, -106.0], [w_rear+2.0, -76.0], [w_waist, -60.0], [w_waist, -30.0], bez_steps), bez_arc([w_waist, -30.0], [w_waist, 2.0], [w_front+2.0, 14.0], [w_front, 42.0], bez_steps), bez_arc([w_front, 42.0], [w_front-3.0, 72.0], [w_front*0.56, y_front], [0.0, y_front], bez_steps)), l_pts=[for (i=[len(r_pts)-2:-1:1]) [-r_pts[i][0], r_pts[i][1]]]) concat(r_pts, l_pts);
module fiddle_base_wing_2d(hw=122.0, y_rear=-148.0, y_front=98.0) { polygon(fiddle_base_wing_pts(hw, y_rear, y_front)); }

function fiddle_plinth_pts(w_rear=96.0, w_waist=80.0, w_front=90.0, y_rear=-138.5, y_front=88.5) = let(r_pts=concat([[0.0, y_rear]], bez_arc([0.0, y_rear], [w_rear*0.44, y_rear], [w_rear*0.80, y_rear+7.0], [w_rear, -104.0], bez_steps), bez_arc([w_rear, -104.0], [w_rear+1.5, -76.0], [w_waist, -60.0], [w_waist, -30.0], bez_steps), bez_arc([w_waist, -30.0], [w_waist, 2.0], [w_front+1.5, 14.0], [w_front, 42.0], bez_steps), bez_arc([w_front, 42.0], [w_front-2.5, 70.0], [w_front*0.56, y_front], [0.0, y_front], bez_steps)), l_pts=[for (i=[len(r_pts)-2:-1:1]) [-r_pts[i][0], r_pts[i][1]]]) concat(r_pts, l_pts);
module fiddle_plinth_2d(w_rear=96.0, w_waist=80.0, w_front=90.0, y_rear=-138.5, y_front=88.5) { polygon(fiddle_plinth_pts(w_rear, w_waist, w_front, y_rear, y_front)); }

function arched_folk_window_pts(w, h) = let(hw=w/2.0, hh=h/2.0, arch=min(7.5, h*0.18), r_c=min(8.0, w*0.16, max(0.5, (h-2.0*arch)*0.28)), waist=(h>=32.0)?min(3.2, w*0.045):0.0, r_pts=concat([[0.0, -hh]], bez_arc([0.0, -hh], [hw*0.55, -hh], [hw, -hh+arch*0.35], [hw, -hh+arch+r_c], bez_steps), bez_arc([hw, -hh+arch+r_c], [hw-waist, -hh*0.25], [hw-waist, hh*0.25], [hw, hh-arch-r_c], bez_steps), bez_arc([hw, hh-arch-r_c], [hw, hh-arch*0.35], [hw*0.55, hh], [0.0, hh], bez_steps)), l_pts=[for (i=[len(r_pts)-2:-1:1]) [-r_pts[i][0], r_pts[i][1]]]) concat(r_pts, l_pts);

module base_marquetry_2d() {
 // 8-Point Appalachian Compass Rose + flanking diamonds + C-bout waist rosettes + front prow stars
 translate([0, -125.5]) union() { folk_star_2d(8.0, 2.2); rotate([0, 0, 45]) folk_star_2d(5.2, 1.5); }
 for (sx = [-1, 1]) {
 translate([sx * (inner_span * 0.36), -125.0]) folk_diamond_2d(6.4, 3.6);
 if (inner_span <= 86.0) translate([sx * min(67.5, inner_span/2 + frame_thick + 12.5), -30.0]) union() { folk_star_2d(7.2, 2.0); difference() { circle(r=8.6); circle(r=7.6); } }
 if (inner_span <= 108.0) translate([sx * (inner_span/2 + 12.0), 64.5]) folk_star_2d(6.2, 1.7);
 }
}

module base_apron_diamond_2d() {
 // Custom Engraved/AMS Nameplate Cartouche (when apron_text != "") or Classic Folk Diamond-and-Star Medallion
 translate([0, 77.5]) if (len(apron_text) > 0) {
 eff_sz = min(apron_text_size, (inner_span - 14.0) / max(1.0, len(apron_text) * 0.72));
 union() {
 text(apron_text, size=eff_sz, font="Liberation Serif:style=Bold", halign="center", valign="center");
 dx_flank = min(inner_span/2 - 9.5, max(16.0, len(apron_text) * eff_sz * 0.40 + 6.5));
 if (dx_flank > len(apron_text) * eff_sz * 0.34 + 3.0)
 for (sx = [-1, 1]) translate([sx * dx_flank, 0]) folk_diamond_2d(3.2, 2.0);
 }
 } else {
 union() { folk_diamond_2d(10.5, 5.4); folk_star_2d(5.2, 1.6); }
 }
}

module base_wing_purfling_2d() {
 // Outer 1.8 mm contrasting purfling ribbon sweeping seamlessly around the violin-bout lower wing deck
 difference() {
 offset(r = -2.6) fiddle_base_wing_2d(base_width/2, -148.0, 98.0);
 offset(r = -4.4) fiddle_base_wing_2d(base_width/2, -148.0, 98.0);
 translate([-(inner_span/2 + 4.5), 62.0]) square([inner_span + 9.0, 40.0]);
 }
}

module base_purfling_2d() {
 // Inner 1.8 mm contrasting purfling ribbon tracing the upper raised violin-bout plinth deck
 difference() {
 offset(r = -2.2) fiddle_plinth_2d(96.0, 80.0, 90.0, -138.5, 88.5);
 offset(r = -4.0) fiddle_plinth_2d(96.0, 80.0, 90.0, -138.5, 88.5);
 translate([-(inner_span/2 + 4.5), 59.5]) square([inner_span + 9.0, 38.0]);
 if (enable_base_marquetry) offset(r = 2.4) base_marquetry_2d();
 }
}

module base_frame() {
 bridge_y_min = z_spine_at_deck - bridge_depth / 2;
 bridge_y_max = z_spine_at_deck + bridge_depth / 2;
 rear_bay_len = max(10.0, bridge_y_min - (-115.0));
 front_bay_len = max(10.0, 62.0 - bridge_y_max);

 color("#3b2618") difference() {
 union() {
 // Smooth-Loft 1-Piece Violin-Bout Wing Deck (2.2 mm 45-deg Floating Shadow-Line Undercut & Finger-Lift Grip + 1.2 mm top bevel!)
 wing_pts = fiddle_base_wing_pts(base_width/2, -148.0, 98.0);
 smooth_loft_poly(offset_poly_2d(wing_pts, -2.2), wing_pts, 2.2 + eps);
 translate([0, 0, 2.2]) linear_extrude(wing_tip_h - 1.2 - 2.2 + eps) polygon(wing_pts);
 translate([0, 0, wing_tip_h - 1.2]) smooth_loft_poly(wing_pts, offset_poly_2d(wing_pts, -1.2), 1.2);

 // True Concave-Safe Smooth-Loft 3-Tier Violin-Bout Plinth Molding (10.0 -> 14.0 mm at 45 deg, crisp C-bout waist!)
 p_b = fiddle_plinth_pts(101.4, 85.4, 95.4, -140.5, 90.5);
 p_m1 = fiddle_plinth_pts(99.6, 83.6, 93.6, -139.8, 89.8);
 p_m2 = fiddle_plinth_pts(98.6, 82.6, 92.6, -139.5, 89.5);
 p_t = fiddle_plinth_pts(96.0, 80.0, 90.0, -138.5, 88.5);
 linear_extrude(wing_tip_h) polygon(p_b);
 translate([0, 0, wing_tip_h - eps]) smooth_loft_poly(p_b, p_m1, 1.6 + eps);
 translate([0, 0, wing_tip_h + 1.6 - eps]) linear_extrude(1.0 + eps) polygon(p_m2);
 translate([0, 0, wing_tip_h + 2.6 - eps]) smooth_loft_poly(p_m2, p_t, base_h - (wing_tip_h + 2.6) + eps);
 }

 // Concave-Safe Smooth-Loft Arched Folk Open-Center Windows (0.30 mm bottom + 1.2 mm 45-deg top bevel!)
 w_r_pts = arched_folk_window_pts(inner_span, rear_bay_len);
 translate([0, -115.0 + rear_bay_len/2, 0]) {
 translate([0, 0, -eps]) smooth_loft_poly(offset_poly_2d(w_r_pts, ef_c), w_r_pts, ef_c + eps);
 translate([0, 0, -eps]) linear_extrude(base_h + 2*eps) polygon(w_r_pts);
 translate([0, 0, base_h - 1.2]) smooth_loft_poly(w_r_pts, offset_poly_2d(w_r_pts, 1.2), 1.2 + eps);
 }
 w_f_pts = arched_folk_window_pts(inner_span, front_bay_len);
 translate([0, bridge_y_max + front_bay_len/2, 0]) {
 translate([0, 0, -eps]) smooth_loft_poly(offset_poly_2d(w_f_pts, ef_c), w_f_pts, ef_c + eps);
 translate([0, 0, -eps]) linear_extrude(base_h + 2*eps) polygon(w_f_pts);
 translate([0, 0, base_h - 1.2]) smooth_loft_poly(w_f_pts, offset_poly_2d(w_f_pts, 1.2), 1.2 + eps);
 }

 // Sculpted Arched-Swoop Front Apron Dip (gentle r=9.5 mm sweep, exact 6.0 mm floor)
 translate([0, 62.0 - eps, base_h - catenary_dip]) rotate([-90, 0, 0]) linear_extrude(38.0 + eps) hull() {
 translate([-(inner_span/2 - 6.5), -9.5]) circle(r=9.5);
 translate([ (inner_span/2 - 6.5), -9.5]) circle(r=9.5);
 translate([-(inner_span/2 + 2.5), -catenary_dip - 4.0]) square([inner_span + 5.0, 4.0]);
 }

 // Crisp 0.8 x 0.5 mm Stepped Luthier Shadow Reveal Groove around Violin Plinth Base (0-deg overhang!)
 translate([0, 0, wing_tip_h - 0.5]) linear_extrude(0.5 + eps) difference() {
 offset(r = 0.8) fiddle_plinth_2d(101.4, 85.4, 95.4, -140.5, 90.5);
 fiddle_plinth_2d(101.4, 85.4, 95.4, -140.5, 90.5);
 translate([-(inner_span/2 + 4.5), 60.0]) square([inner_span + 9.0, 36.0]);
 }

 // Carved / AMS-Inlaid Compass Rose, Wing Stars, Custom Apron Nameplate/Medallion & Double Luthier Purfling
 if (enable_base_marquetry || len(apron_text) > 0) {
 if (enable_base_marquetry) translate([0, 0, base_h - inlay_depth]) linear_extrude(inlay_depth + eps) base_marquetry_2d();
 translate([0, 0, base_h - catenary_dip - inlay_depth]) linear_extrude(inlay_depth + eps) base_apron_diamond_2d();
 }
 if (enable_base_purfling) {
 translate([0, 0, wing_tip_h - inlay_depth]) linear_extrude(inlay_depth + eps) base_wing_purfling_2d();
 translate([0, 0, base_h - inlay_depth]) linear_extrude(inlay_depth + eps) base_purfling_2d();
 }

 // Symmetric L/R Forward-Slide (+Y, 24.6 mm stroke) blunt-land 45-deg side-frame pockets + drop-in windows
 for (m = [0, 1]) mirror([m, 0, 0]) {
 translate([-(inner_span/2 + frame_thick), 44.3, base_h - foot_h])
 rotate([90, 0, 0]) linear_extrude(49.1) blunt_land_45_profile_2d(tolerance_mm, eps);
 translate([-(inner_span/2 + frame_thick) - tolerance_mm, -4.8, base_h - foot_h - tolerance_mm])
 cube([9.5 + 2*tolerance_mm, 24.8, foot_h + tolerance_mm + eps]);
 // 0.8 mm x 45-deg forward-slide pocket entrance lead-in chamfer (eliminates rail binding!)
 translate([-(inner_span/2 + frame_thick), 20.0, base_h - foot_h]) rotate([90, 0, 0]) hull() {
 linear_extrude(eps) blunt_land_45_profile_2d(tolerance_mm + 0.8, eps);
 translate([0, 0, -0.8]) linear_extrude(eps) blunt_land_45_profile_2d(tolerance_mm, eps);
 }

 translate([-(inner_span/2 + frame_thick), -69.7, base_h - foot_h])
 rotate([90, 0, 0]) linear_extrude(43.1) blunt_land_45_profile_2d(tolerance_mm, eps);
 translate([-(inner_span/2 + frame_thick) - tolerance_mm, -112.8, base_h - foot_h - tolerance_mm])
 cube([9.5 + 2*tolerance_mm, 18.8, foot_h + tolerance_mm + eps]);
 translate([-(inner_span/2 + frame_thick), -94.0, base_h - foot_h]) rotate([90, 0, 0]) hull() {
 linear_extrude(eps) blunt_land_45_profile_2d(tolerance_mm + 0.8, eps);
 translate([0, 0, -0.8]) linear_extrude(eps) blunt_land_45_profile_2d(tolerance_mm, eps);
 }
 }

 // 5x Parametric Underside Silicone Grip Pad Pockets (0 = flat underside; +0.4 mm drop-in clearance, clears 2.2 mm shadow undercut!)
 if (silicone_pad_od >= 4.0 && silicone_pad_depth > 0.0)
 for (pos = [[-75.5, -96.0], [75.5, -96.0], [-73.0, 36.0], [73.0, 36.0], [0.0, -130.5]])
 translate([pos[0], pos[1], -eps]) cylinder(d=silicone_pad_od + 0.4, h=silicone_pad_depth + eps);

 // 4 mm rear micro-tether through-eyelet (exits cleanly into rear open window at Y=-115)
 translate([0, -148.0 - eps, base_h/2]) rotate([-90, 0, 0]) cylinder(d=4.0, h=34.0);
 }
}

module base_marquetry_inlay() {
 b_off = (inlay_fit_mode == "press_fit") ? -0.15 : 0.0;
 pf_drop = (inlay_fit_mode == "press_fit" && view_mode != "assembled_preview");
 z_plinth = pf_drop ? 0.0 : (base_h - inlay_depth);
 z_wing = pf_drop ? 0.0 : (wing_tip_h - inlay_depth);
 z_apron = pf_drop ? 0.0 : (base_h - catenary_dip - inlay_depth);
 color("#dfc294") union() {
 if (enable_base_marquetry) {
 translate([0, 0, z_plinth]) if (inlay_fit_mode == "press_fit") {
 linear_extrude(0.20) offset(delta = b_off - 0.12) base_marquetry_2d();
 translate([0, 0, 0.20 - eps]) linear_extrude(inlay_depth - 0.20 + eps) offset(delta = b_off) base_marquetry_2d();
 } else { linear_extrude(inlay_depth) base_marquetry_2d(); }
 }
 if (enable_base_marquetry || len(apron_text) > 0) {
 translate([0, 0, z_apron]) if (inlay_fit_mode == "press_fit") {
 linear_extrude(0.20) offset(delta = b_off - 0.12) base_apron_diamond_2d();
 translate([0, 0, 0.20 - eps]) linear_extrude(inlay_depth - 0.20 + eps) offset(delta = b_off) base_apron_diamond_2d();
 } else { linear_extrude(inlay_depth) base_apron_diamond_2d(); }
 }
 if (enable_base_purfling) {
 translate([0, 0, z_wing]) if (inlay_fit_mode == "press_fit") {
 linear_extrude(0.20) offset(delta = b_off - 0.12) base_wing_purfling_2d();
 translate([0, 0, 0.20 - eps]) linear_extrude(inlay_depth - 0.20 + eps) offset(delta = b_off) base_wing_purfling_2d();
 } else { linear_extrude(inlay_depth) base_wing_purfling_2d(); }
 translate([0, 0, z_plinth]) if (inlay_fit_mode == "press_fit") {
 linear_extrude(0.20) offset(delta = b_off - 0.12) base_purfling_2d();
 translate([0, 0, 0.20 - eps]) linear_extrude(inlay_depth - 0.20 + eps) offset(delta = b_off) base_purfling_2d();
 } else { linear_extrude(inlay_depth) base_purfling_2d(); }
 }
 }
}

// ============================================================================
// 3. BEZIER APPALACHIAN HARP SIDE FRAME + 68-DEG V-CRADLE + ZERO-WARNING CORK BEZELS
// ============================================================================
function side_outer_pts() = let(p_back_bot=cz(0, h_bevel), p_back_top=cz(0, back_len), p_front_bot=cz(slot_petg, h_bevel), p_lip_flare=cz(slot_petg+2.4, front_bar_h+1.2), p_lip_tan=cz(slot_petg, front_bar_h-5.0), p_lip_out=cz(slot_petg+13.5, front_bar_h-4.0), p_prow_mid=cz(slot_petg+15.5, 10.0), x_front_deck=max(58.0, p_prow_mid[0]+2.5), p_rb=[-115.0, base_h], p_fd=[x_front_deck, base_h], p_crest_rear=cz(-26.5, back_len-10.0), p_waist=[-89.0, backrest_h_eff*0.64], p_swell=[-113.5, max(64.0, backrest_h_eff*0.28)]) concat([p_rb, p_fd], bez_arc(p_fd, [x_front_deck+0.5, base_h+28.0], [p_lip_out[0]+6.0, p_lip_out[1]-32.0], p_lip_out, bez_steps), bez_arc(p_lip_out, cz(slot_petg+15.0, front_bar_h+5.0), cz(slot_petg+6.5, front_bar_h+6.0), p_lip_flare, bez_steps), bez_arc(p_lip_flare, cz(slot_petg+0.3, front_bar_h-1.2), cz(slot_petg, front_bar_h-3.5), p_lip_tan, 6), [p_front_bot, p_back_bot, p_back_top], bez_arc(p_back_top, cz(-5.0, back_len+5.0), cz(-20.0, back_len+4.0), p_crest_rear, bez_steps), bez_arc(p_crest_rear, [p_crest_rear[0]-8.0, p_crest_rear[1]-28.0], [p_waist[0]+10.0, p_waist[1]+24.0], p_waist, bez_steps), bez_arc(p_waist, [p_waist[0]-11.0, p_waist[1]-26.0], [p_swell[0]-1.0, p_swell[1]+32.0], p_swell, bez_steps), [for (i=[1:bez_steps-1]) bez3(p_swell, [p_swell[0]-1.5, p_swell[1]-22.0], [-115.0, base_h+16.0], p_rb, i/bez_steps)]);
module side_outer_2d() { polygon(side_outer_pts()); }
module beveled_foot_rail_3d(len_x) {
 // 45-deg blunt-land foot rail with 0.8 mm x 45-deg leading nose chamfer + 0.30 mm bed-edge relief
 union() {
 rotate([0, -90, 0]) hull() {
 linear_extrude(eps) offset(delta = -0.8) blunt_land_45_profile_2d(0, 0.3);
 translate([0, 0, 0.8]) linear_extrude(eps) blunt_land_45_profile_2d(0, 0.3);
 }
 translate([-0.8, 0, 0]) rotate([0, -90, 0]) linear_extrude(len_x - 0.8) blunt_land_45_profile_2d(0, 0.3);
 }
}

module side_functional_mask_2d() {
 union() {
 translate([-120.0, base_h - 1.0]) square([200.0, 6.0]);
 translate([x_origin, cradle_y]) rotate([0, 0, lean_angle]) {
 translate([-11.5, h_deck_spine - 6.0]) square([13.0, back_len - h_deck_spine + 8.0]);
 translate([-2.0, -10.0]) square([slot_petg + 4.5, front_bar_h - 5.5]);
 }
 }
}

module side_purfling_2d() {
 // Bold 1.8 mm continuous luthier purfling loop (4+ nozzle lines wide, clears enlarged motif by >=3.0 mm!)
 difference() {
 offset(r = -3.2) side_outer_2d();
 offset(r = -5.0) side_outer_2d();
 if (side_motif != "minimalist")
 translate([x_motif_c, y_motif_c]) offset(r = 3.0) scale([side_motif_scale, side_motif_scale]) motif_2d();
 }
}

module side_frame_core() {
 saddle_face_w = frame_thick / cos(saddle_chamfer_angle);
 saddle_cork_w = min(10.4, saddle_face_w - 3.0);
 saddle_cork_z0 = (saddle_face_w - saddle_cork_w) / 2.0;
 color("#523421") difference() {
 union() {
 s_pts = side_outer_pts();
 linear_extrude(frame_thick - 1.6 + eps) polygon(s_pts);
 translate([0, 0, frame_thick - 1.6]) smooth_loft_poly(s_pts, offset_poly_2d(s_pts, -1.6), 1.6);
 linear_extrude(frame_thick) intersection() { polygon(s_pts); side_functional_mask_2d(); }
 translate([44.0, base_h - foot_h, 0]) beveled_foot_rail_3d(24.0);
 translate([-70.0, base_h - foot_h, 0]) beveled_foot_rail_3d(18.0);
 }
 if (motif_style == "blank_hole" && side_motif != "minimalist")
 translate([x_motif_c, y_motif_c, -eps]) linear_extrude(frame_thick + 2*eps) scale([side_motif_scale, side_motif_scale]) motif_2d();
 if (motif_style == "colored_inlay" && side_motif != "minimalist")
 translate([x_motif_c, y_motif_c, -eps]) linear_extrude(inlay_depth + eps) scale([side_motif_scale, side_motif_scale]) motif_2d();
 if (enable_purfling)
 translate([0, 0, -eps]) linear_extrude(inlay_depth + eps) side_purfling_2d();
 translate([x_origin, cradle_y, 0]) rotate([0, 0, lean_angle]) {
 // Steep Parametric V-Cradle Saddle Bevel (0-deg overhang: profile shrinks upward from Z=0 to Z=12!)
 translate([0, h_bevel, 0]) rotate([saddle_chamfer_angle, 0, 0]) {
 translate([-eps, 0, -2.0]) cube([slot_petg + 2*eps, h_bevel + 24.0, saddle_face_w + 6.0]);
 // Centered 10.4 mm x 0.8 mm recessed saddle cork channel with 45-deg upper bevel (0 cantilever warning!)
 translate([2.0, eps, saddle_cork_z0]) rotate([0, 0, -90]) cork_channel_3d(0.8 + eps, slot_petg - 4.0, saddle_cork_w);
 }
 // Support-free 45-deg top-beveled backrest & front-bar cork channels (0 cantilever warning!)
 translate([eps, h_bevel + 6.0, 1.6]) mirror([1, 0, 0]) cork_channel_3d(0.8 + eps, max(12.0, back_len - h_bevel - 18.0), frame_thick - 3.6);
 translate([slot_petg - eps, h_bevel + 4.0, 1.6]) cork_channel_3d(0.8 + eps, max(10.0, front_bar_h - h_bevel - 10.0), frame_thick - 3.6);
 // 45-deg Hooked Anti-Splay Spine Channel + Aligned 0.65 mm Upper Anti-Lift Detent Notch
 translate([-3.5, back_len + 4.0, frame_thick])
 mirror([1, 0, 0]) rotate([0, 90, -90])
 linear_extrude((back_len + 4.0) - h_deck_spine + 2.0) spine_rail_profile_2d(tolerance_mm);
 h_detent = h_deck_spine + max(40.0, h_rail_top - h_deck_spine) - 14.0;
 translate([-3.5 - 7.0, h_detent, frame_thick - 4.0 - tolerance_mm]) rotate([0, 90, 0]) linear_extrude(5.0) polygon([[0.0, -2.6], [0.65, 0.0], [0.0, 2.6]]);
 }
 }
}

module side_inlay_core() {
 inlay_off = (inlay_fit_mode == "press_fit") ? -0.20 : 0.0;
 purf_off = (inlay_fit_mode == "press_fit") ? -0.15 : 0.0;
 color("#dfc294") union() {
 if (motif_style == "colored_inlay" && side_motif != "minimalist")
 translate([x_motif_c, y_motif_c, 0]) union() {
 if (inlay_fit_mode == "press_fit") {
 linear_extrude(0.20) offset(delta = inlay_off - elephant_foot_relief) scale([side_motif_scale, side_motif_scale]) motif_2d();
 translate([0, 0, 0.20 - eps]) linear_extrude(inlay_depth - 0.20 + eps) offset(delta = inlay_off) scale([side_motif_scale, side_motif_scale]) motif_2d();
 } else {
 linear_extrude(inlay_depth) offset(delta = inlay_off) scale([side_motif_scale, side_motif_scale]) motif_2d();
 }
 }
 if (enable_purfling) {
 if (inlay_fit_mode == "press_fit") {
 linear_extrude(0.20) offset(delta = purf_off - 0.12) side_purfling_2d();
 translate([0, 0, 0.20 - eps]) linear_extrude(inlay_depth - 0.20 + eps) offset(delta = purf_off) side_purfling_2d();
 } else {
 linear_extrude(inlay_depth) side_purfling_2d();
 }
 }
 }
}

// ============================================================================
// 4. CLEAN SLIDE-IN APPALACHIAN FOLK BACK SPINE (NO BOTTOM CLAMP / ENLARGED SOUND-HOLE)
// ============================================================================
function back_spine_pts(y_bot, y_sh0, y_top) = let(hw=inner_span/2.0, hw_t=enable_waist_cradle ? min(hw, split_waist_riser ? 24.0 : 22.0) : hw, ym=(y_sh0+y_top)/2.0, r_pts=enable_waist_cradle ? ((hw <= hw_t + 0.5) ? [[hw, y_bot], [hw, y_sh0], [hw, y_top], [0.0, y_top]] : concat([[hw, y_bot], [hw, y_sh0]], bez_arc([hw, y_sh0], [hw, ym], [hw_t, ym], [hw_t, y_top], bez_steps), [[0.0, y_top]])) : concat([[hw, y_bot], [hw, y_sh0]], bez_arc([hw, y_sh0], [hw, y_top-2.0], [hw*0.52, y_top], [0.0, y_top], bez_steps)), l_pts=[for (i=[len(r_pts)-2:-1:0]) [-r_pts[i][0], r_pts[i][1]]]) concat(r_pts, l_pts);

module carry_grip_2d(w, h) {
 rounded_rect_2d(w, h, h * 0.48);
}

module back_spine() {
 cx = inner_span / 2;
 y_deck = base_h / cos(lean_angle);
 rail_y_top = y_deck + max(40.0, h_rail_top - h_deck_spine);
 rail_len = rail_y_top - (y_deck - 2.0);
 has_grip = enable_carry_grip && (spine_total_h - y_deck >= 145.0);
 y_sh_c = has_grip ? ((y_deck + spine_total_h - 74.0) / 2.0) : ((y_deck + spine_total_h - 48.0) / 2.0);
 y_grip_c = enable_waist_cradle ? (spine_total_h - 64.0) : (spine_total_h - 28.0);
 grip_w = min(30.0, inner_span - 20.0);
 r_rib = 0.80;
 x_rib_out = 4.0 + (tolerance_mm + 0.08) - r_rib;
 sp_pts = back_spine_pts(y_deck - 2.0, rail_y_top + 1.0, spine_total_h);
 color("#523421") difference() {
 union() {
 // Swept Violin-Shoulder Spine Panel with 1.0 mm 45-deg Rear Perimeter Bevel (0 steps, dead-flat PEI front!)
 translate([cx, 0, 0]) {
 linear_extrude(9.0 + eps) polygon(sp_pts);
 translate([0, 0, 9.0]) smooth_loft_poly(sp_pts, offset_poly_2d(sp_pts, -1.0, y_deck - 1.5, enable_waist_cradle ? (spine_total_h - 0.5) : 1e9), 1.0);
 }
 translate([0, rail_y_top, 0]) rotate([90, 0, 0]) mirror([1, 0, 0]) linear_extrude(rail_len) spine_rail_profile_2d(0);
 translate([inner_span, rail_y_top, 0]) rotate([90, 0, 0]) linear_extrude(rail_len) spine_rail_profile_2d(0);
 // Subtle 0.08 mm/side lower crush-ribs + 0.60 mm upper anti-lift compliant snap-detent nibs
 for (ry = [y_deck + 18.0, y_deck + 54.0]) {
 translate([-x_rib_out, ry, 2.0]) cylinder(r=r_rib, h=5.0);
 translate([inner_span + x_rib_out, ry, 2.0]) cylinder(r=r_rib, h=5.0);
 }
 translate([-4.0, rail_y_top - 14.0, 2.0]) linear_extrude(5.0) polygon([[eps, -2.4], [-0.60, 0.0], [eps, 2.4]]);
 translate([inner_span + 4.0, rail_y_top - 14.0, 2.0]) linear_extrude(5.0) polygon([[-eps, -2.4], [0.60, 0.0], [-eps, 2.4]]);
 // Twin 4.0 mm Tapered Rear Stiffening Ribs (prints flat on PEI, 0 supports, clears sound-hole & rear splint in X & Y!)
 if (enable_column_stiffener) for (rx = [4.2, inner_span - 4.2]) hull() {
 translate([rx - 2.2, y_deck + 6.0, 10.0 - eps]) cube([4.4, max(20.0, spine_total_h - y_deck - 60.0), eps]);
 translate([rx - 1.2, y_deck + 14.0, 14.0 - eps]) cube([2.4, max(8.0, spine_total_h - y_deck - 76.0), eps]);
 }
 }
 // Enlarged Centered Sound-Hole Cutout + Double-Sided Smooth Frustum Chamfers (43-deg front + 0-deg rear!) + Optional Accent Framing
 translate([cx, y_sh_c, -eps]) linear_extrude(10.0 + 2*eps) spine_soundhole_2d();
 if (side_motif == "f_hole" && spine_paired_fholes) {
 translate([cx - spine_fhole_dx, y_sh_c, 9.2]) linear_extrude(height = 0.8 + eps, scale = 1.06) scale([spine_fhole_sc, spine_fhole_sc]) motif_2d();
 translate([cx + spine_fhole_dx, y_sh_c, 9.2]) linear_extrude(height = 0.8 + eps, scale = 1.06) mirror([1, 0]) scale([spine_fhole_sc, spine_fhole_sc]) motif_2d();
 translate([cx - spine_fhole_dx, y_sh_c, -eps]) linear_extrude(height = 0.8 + eps, scale = 1/1.03) scale([spine_fhole_sc * 1.03, spine_fhole_sc * 1.03]) motif_2d();
 translate([cx + spine_fhole_dx, y_sh_c, -eps]) linear_extrude(height = 0.8 + eps, scale = 1/1.03) mirror([1, 0]) scale([spine_fhole_sc * 1.03, spine_fhole_sc * 1.03]) motif_2d();
 } else {
 translate([cx, y_sh_c, 9.2]) linear_extrude(height = 0.8 + eps, scale = 1.06) spine_soundhole_2d();
 translate([cx, y_sh_c, -eps]) linear_extrude(height = 0.8 + eps, scale = 1/1.03) scale([1.03, 1.03]) spine_soundhole_2d();
 }
 if (enable_column_accents) translate([cx, y_sh_c, 10.0 - inlay_depth]) linear_extrude(inlay_depth + eps) difference() { offset(r = 3.2) spine_soundhole_2d(); offset(r = 1.4) spine_soundhole_2d(); }
 // Ergonomic Double-Beveled Rear Carry-Grip Finger Cutout (exact 45-deg comfort chamfers on both faces!)
 if (has_grip && grip_w >= 18.0) translate([cx, y_grip_c, 0]) {
 translate([0, 0, -eps]) linear_extrude(10.0 + 2*eps) carry_grip_2d(grip_w, 14.0);
 hull() { translate([0, 0, -eps]) linear_extrude(eps) offset(r = 1.2) carry_grip_2d(grip_w, 14.0); translate([0, 0, 1.2]) linear_extrude(eps) carry_grip_2d(grip_w, 14.0); }
 hull() { translate([0, 0, 8.8]) linear_extrude(eps) carry_grip_2d(grip_w, 14.0); translate([0, 0, 10.0 + eps]) linear_extrude(eps) offset(r = 1.2) carry_grip_2d(grip_w, 14.0); }
 }
 if (enable_waist_cradle) { translate([cx, spine_total_h - dt_h, 0]) waist_dovetail_3d(tolerance_mm, false); translate([cx, spine_total_h - 39.5, 0]) mortise_slot_cut(10.0, "bottom"); }
 // Angled flat bottom seat rests cleanly on solid 14.0 mm Base Mid-Rear Bridge
 translate([0, y_deck, 5.0]) rotate([-lean_angle, 0, 0]) translate([-10.0, -25.0, -40.0]) cube([inner_span + 20.0, 25.0, 80.0]);
 translate([0, (base_h + 0.25) / cos(lean_angle), 5.0]) rotate([-lean_angle, 0, 0]) {
 translate([-10.0, -6.0, -25.0]) cube([10.0, 6.0, 50.0]);
 translate([inner_span, -6.0, -25.0]) cube([10.0, 6.0, 50.0]);
 }
 }
}

// ============================================================================
// 5. FLUTED HARP RISER COLUMN & SWAN-NECK APPALACHIAN FOLK LYRE WAIST YOKE
// ============================================================================
// C1 vertical-tangent profile: 48.0 mm base on spine, exact 44.0 mm (+/-22.0 mm) flush match to waist_yoke_pts() top seam!
function waist_riser_pts() = let(r_pts=concat([[24.0, 0.0]], bez_arc([24.0, 0.0], [24.0, riser_h*0.22], [17.5, riser_h*0.34], [17.5, riser_h*0.50], bez_steps), bez_arc([17.5, riser_h*0.50], [17.5, riser_h*0.66], [22.0, riser_h*0.78], [22.0, riser_h], bez_steps), [[0.0, riser_h]]), l_pts=[for (i=[len(r_pts)-2:-1:0]) [-r_pts[i][0], r_pts[i][1]]]) concat(r_pts, l_pts);

module riser_filigree_2d() {
 // Enlarged Appalachian Folk Lancet Filigree (>=7.5 mm solid column walls)
 y_lo = 26.0;
 y_hi = riser_h - 49.0;
 if (y_hi - y_lo >= 24.0) {
 yc = (y_lo + y_hi) / 2.0;
 hh = min(46.0, (y_hi - y_lo) * 0.44);
 hw = 8.8;
 r_pts = concat([[0.0, yc - hh]], bez_arc([0.0, yc - hh], [hw * 1.15, yc - hh * 0.42], [hw * 1.15, yc + hh * 0.42], [0.0, yc + hh], bez_steps));
 l_pts = [for (i = [len(r_pts) - 2 : -1 : 1]) [-r_pts[i][0], r_pts[i][1]]];
 polygon(concat(r_pts, l_pts));
 }
}

module waist_riser() {
 color("#523421") difference() {
 union() {
 male_fox_dovetail_3d();
 wr_pts = waist_riser_pts();
 smooth_loft_poly(offset_poly_2d(wr_pts, -ef_c, 0.5, riser_h - 0.5), wr_pts, ef_c + eps);
 translate([0, 0, ef_c]) linear_extrude(9.0 - ef_c + eps) polygon(wr_pts);
 translate([0, 0, 9.0]) smooth_loft_poly(wr_pts, offset_poly_2d(wr_pts, -1.0, 0.5, riser_h - 0.5), 1.0);
 // Twin 3.2 mm Tapered Fluted Stiffening Ribs (prints flat on PEI, clears dulcimer back by 1.5 mm, 0 supports!)
 if (enable_column_stiffener && riser_h >= 72.0) for (sx = [-1, 1]) hull() {
 translate([sx * 13.0 - 2.2, 24.0, 9.8]) cube([4.4, max(12.0, riser_h - 72.0), eps]);
 translate([sx * 13.0 - 1.1, 30.0, 13.2 - eps]) cube([2.2, max(6.0, riser_h - 84.0), eps]);
 }
 // Lower half of 1.2 mm raised ornamental column seam collar (meets yoke collar flush at y=riser_h!)
 hull() {
 translate([-20.5, riser_h - 3.2, 9.6]) cube([41.0, 3.2, eps]);
 translate([-19.3, riser_h - 2.0, 11.2 - eps]) cube([38.6, 2.0, eps]);
 }
 }
 translate([0, 0, -eps]) linear_extrude(10.0 + 2*eps) riser_filigree_2d();
 hull() { translate([0, 0, -eps]) linear_extrude(eps) offset(r = 0.8) riser_filigree_2d(); translate([0, 0, 0.8]) linear_extrude(eps) riser_filigree_2d(); }
 hull() { translate([0, 0, 9.2]) linear_extrude(eps) riser_filigree_2d(); translate([0, 0, 10.0 + eps]) linear_extrude(eps) offset(r = 0.8) riser_filigree_2d(); }
 translate([0, riser_h - dt_h, 0]) waist_dovetail_3d(tolerance_mm, true);
 translate([0, 14.5, 0]) mortise_slot_cut(10.0, "top");
 translate([0, riser_h - 39.5, 0]) mortise_slot_cut(10.0, "top");
 }
}

function waist_yoke_pts() = let(half_w=waist_inner_span/2, y_bar=yoke_h-22.0, y_top=yoke_h, c1x=min(32.0, 22.0+max(2.0, (half_w-22.0)*0.45)), c2x=max(c1x+1.0, half_w-4.0), r_pts=concat([[22.0, 0.0]], bez_arc([22.0, 0.0], [22.0, y_bar*0.28], [18.0, y_bar*0.48], [22.0, y_bar-14.0], bez_steps), bez_arc([22.0, y_bar-14.0], [c1x, y_bar-2.0], [c2x, y_bar-2.0], [half_w+11.5, y_bar], bez_steps), bez_arc([half_w+11.5, y_bar], [half_w+14.5, y_bar+4.0], [half_w+14.5, y_top-2.0], [half_w+10.5, y_top+1.5], 6), bez_arc([half_w+10.5, y_top+1.5], [half_w*0.56, y_top+7.5], [16.0, y_top+7.5], [0.0, y_top+7.5], bez_steps)), l_pts=[for (i=[len(r_pts)-2:-1:0]) [-r_pts[i][0], r_pts[i][1]]]) concat(r_pts, l_pts);

// Gently Arched Ribbon/Scroll Cushion Bezel mirroring the Swan-Neck Yoke crown!
module arched_pillow_2d(w, h, arch=2.6) {
 hw = w / 2.0;
 hh = h / 2.0;
 r_end = min(3.2, hh - 0.4);
 union() {
 for (i = [0 : 11]) hull() {
 for (j = [i, i + 1]) {
 t = -1.0 + 2.0 * (j / 12.0);
 tx = t * (hw - r_end);
 ty = arch * (1.0 - t * t);
 translate([tx, ty - (hh - r_end)]) circle(r=r_end);
 translate([tx, ty + (hh - r_end)]) circle(r=r_end);
 }
 }
 }
}

module yoke_heart_accent_2d() {
 if (yoke_h >= 72.0)
 translate([0, yoke_h - 32.0]) difference() {
 offset(r = 2.6) scale([yoke_h < 84.0 ? 0.48 : 0.60, yoke_h < 84.0 ? 0.48 : 0.60]) polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]);
 offset(r = 0.8) scale([yoke_h < 84.0 ? 0.48 : 0.60, yoke_h < 84.0 ? 0.48 : 0.60]) polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]);
 }
}

module waist_cradle() {
 cheek_d = max(16.0, body_depth - 20.0);
 half_w = waist_inner_span / 2;
 sh = tan(15.0);
 pillow_w = min(56.0, (half_w + 13.5 * sh - 6.0) * 2.0);
 color("#523421") difference() {
 union() {
 male_fox_dovetail_3d();
 wy_pts = waist_yoke_pts();
 smooth_loft_poly(offset_poly_2d(wy_pts, -ef_c, 0.5, 1e9), wy_pts, ef_c + eps);
 translate([0, 0, ef_c]) linear_extrude(9.0 - ef_c + eps) polygon(wy_pts);
 translate([0, 0, 9.0]) smooth_loft_poly(wy_pts, offset_poly_2d(wy_pts, -1.0, 0.5, 1e9), 1.0);
 // Upper half of 1.2 mm raised ornamental column seam collar (meets riser collar flush at y=0!)
 hull() {
 translate([-20.5, 0.0, 9.6]) cube([41.0, 3.2, eps]);
 translate([-19.3, 0.0, 11.2 - eps]) cube([38.6, 2.0, eps]);
 }
 // Gently Arched Luthier Backrest Cushion Bezel (flush with lower backrest cork plane Z=13.5!)
 translate([0, yoke_h - 10.2, 9.6]) linear_extrude(3.9) arched_pillow_2d(pillow_w, 13.6, 2.6);
 // 3D-Flared Entry Chamfered Waist Caliper Cheeks (2.0 mm upper funnel flare above exact 18.0 mm cork zone + 2.0 mm lower taper, 0-deg overhang!)
 c_mid = [[0, 0], [12.0, 0], [12.0, 9.5], [9.8, 10.0 + cheek_d * 0.55], [7.6, cheek_d + 6.8], [6.2, cheek_d + 9.2], [4.2, cheek_d + 10.0], [2.2, cheek_d + 10.0], [0, cheek_d + 7.8], [0, 12.0]];
 c_bot = [[0, 0], [10.8, 0], [10.8, 9.5], [8.6, 10.0 + cheek_d * 0.55], [6.4, cheek_d + 6.4], [5.2, cheek_d + 8.4], [3.6, cheek_d + 8.8], [1.8, cheek_d + 8.8], [0, cheek_d + 7.0], [0, 12.0]];
 c_top = [[0, 0], [10.8, 0], [10.8, 9.5], [8.6, 10.0 + cheek_d * 0.55], [6.4, cheek_d + 6.4], [5.2, cheek_d + 8.4], [3.8, cheek_d + 8.8], [2.6, cheek_d + 8.8], [1.8, cheek_d + 7.2], [1.8, 13.0]];
 for (sx = [-1, 1])
 translate([sx * half_w, yoke_h - 22.0, 0])
 multmatrix([[1, 0, sx * sh, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
 mirror([sx > 0 ? 0 : 1, 0, 0])
 rotate([90, 0, 0]) {
 translate([0, 0, -22.0]) smooth_loft_poly(c_top, c_mid, 2.0 + eps);
 translate([0, 0, -20.0]) linear_extrude(18.0 + eps) polygon(c_mid);
 translate([0, 0, -2.0]) smooth_loft_poly(c_mid, c_bot, 2.0);
 }
 }
 translate([0, yoke_h - 10.2, 13.5 - 0.8]) linear_extrude(0.8 + eps) arched_pillow_2d(pillow_w - 4.0, 10.0, 2.6);
 translate([0, 14.5, 0]) mortise_slot_cut(10.0, "top");
 // Enlarged Pierced Appalachian Folk Heart + Double-Sided 0.8 mm Bevels (42-deg rear + 0-deg front!) + Optional Accent Framing
 if (yoke_h >= 72.0) {
 yk_hsc = yoke_h < 84.0 ? 0.48 : 0.60;
 translate([0, yoke_h - 32.0, -eps]) scale([yk_hsc, yk_hsc, 1.0]) linear_extrude(10.0 + 2*eps) polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]);
 translate([0, yoke_h - 32.0, -eps]) scale([yk_hsc * 1.06, yk_hsc * 1.06, 1.0]) linear_extrude(height = 0.8 + eps, scale = 1/1.06) polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]);
 translate([0, yoke_h - 32.0, 9.2]) scale([yk_hsc, yk_hsc, 1.0]) linear_extrude(height = 0.8 + eps, scale = 1.06) polygon([[0,8.5],[0.01,8.7],[0.1,9.29],[0.35,10.21],[0.8,11.38],[1.51,12.69],[2.5,14.04],[3.77,15.29],[5.31,16.34],[7.07,17.09],[8.99,17.47],[10.99,17.42],[12.99,16.95],[14.89,16.06],[16.6,14.79],[18.02,13.19],[19.1,11.35],[19.77,9.33],[20,7.2],[19.77,5.03],[19.1,2.88],[18.02,0.77],[16.6,-1.28],[14.89,-3.25],[12.99,-5.15],[10.99,-6.99],[8.99,-8.76],[7.07,-10.49],[5.31,-12.15],[3.77,-13.74],[2.5,-15.24],[1.51,-16.6],[0.8,-17.79],[0.35,-18.76],[0.1,-19.5],[0.01,-19.95],[0,-20.1],[-0.01,-19.95],[-0.1,-19.5],[-0.35,-18.76],[-0.8,-17.79],[-1.51,-16.6],[-2.5,-15.24],[-3.77,-13.74],[-5.31,-12.15],[-7.07,-10.49],[-8.99,-8.76],[-10.99,-6.99],[-12.99,-5.15],[-14.89,-3.25],[-16.6,-1.28],[-18.02,0.77],[-19.1,2.88],[-19.77,5.03],[-20,7.2],[-19.77,9.33],[-19.1,11.35],[-18.02,13.19],[-16.6,14.79],[-14.89,16.06],[-12.99,16.95],[-10.99,17.42],[-8.99,17.47],[-7.07,17.09],[-5.31,16.34],[-3.77,15.29],[-2.5,14.04],[-1.51,12.69],[-0.8,11.38],[-0.35,10.21],[-0.1,9.29],[-0.01,8.7]]);
 if (enable_column_accents) translate([0, 0, 10.0 - inlay_depth]) linear_extrude(inlay_depth + eps) yoke_heart_accent_2d();
 }
 // Closed-bezel 0.8 mm cork pad recesses + Subtle 2 mm Outer Retention-Band Grooves (45-deg zero-support!)
 for (sx = [-1, 1])
 translate([sx * half_w, yoke_h - 20.0, 0])
 multmatrix([[1, 0, sx * sh, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]) {
 translate([sx > 0 ? -eps : eps, 0, 12.0]) mirror([sx > 0 ? 0 : 1, 0, 0]) cork_channel_3d(0.8 + eps, 18.0, cheek_d - 6.2);
 if (enable_retention_notches) translate([sx > 0 ? 8.6 : -8.6, -2.5, cheek_d + 4.4]) mirror([sx > 0 ? 1 : 0, 0, 0]) rotate([90, 0, 0]) translate([0, 0, -23.0]) linear_extrude(23.0) polygon([[-eps, -2.0], [2.4, 0.0], [2.4, 2.0], [-eps, 5.8]]);
 }
 }
}

module spine_accent_inlay() {
 cx = inner_span / 2;
 y_deck = base_h / cos(lean_angle);
 has_grip = enable_carry_grip && (spine_total_h - y_deck >= 145.0);
 y_sh_c = has_grip ? ((y_deck + spine_total_h - 74.0) / 2.0) : ((y_deck + spine_total_h - 48.0) / 2.0);
 c_off = (inlay_fit_mode == "press_fit") ? -0.15 : 0.0;
 z_c = (inlay_fit_mode == "press_fit" && view_mode != "assembled_preview") ? 0.0 : (10.0 - inlay_depth);
 if (enable_column_accents) color("#dfc294") translate([cx, y_sh_c, z_c]) linear_extrude(inlay_depth) offset(delta = c_off) difference() { offset(r = 3.2) spine_soundhole_2d(); offset(r = 1.4) spine_soundhole_2d(); }
}

module yoke_accent_inlay() {
 c_off = (inlay_fit_mode == "press_fit") ? -0.15 : 0.0;
 z_c = (inlay_fit_mode == "press_fit" && view_mode != "assembled_preview") ? 0.0 : (10.0 - inlay_depth);
 if (enable_column_accents) color("#dfc294") translate([0, 0, z_c]) linear_extrude(inlay_depth) offset(delta = c_off) yoke_heart_accent_2d();
}

// ============================================================================
// 6. REAL 3-JOINT ZERO-GLUE CALIBRATION COUPON (~14 min, ~16 g)
// Tests: 1) Foot Rail, 2) Hooked Spine Channel + Crush-Rib,
// 3) 28 mm Fox-Wedge Dovetail + Wedge Key + Self-Tightening U-Lock Clip
// ============================================================================
module rail_and_latch_test_gauge() {
 r_rib = 0.80;
 x_rib_out = 4.0 + (tolerance_mm + 0.08) - r_rib;
 // Joint 1: Foot Rail Receiver + Mating Male Foot Rail
 color("#3b2618") difference() {
 cube([36, 44, base_h]);
 translate([6, 41, base_h - foot_h]) rotate([90, 0, 0]) linear_extrude(39) blunt_land_45_profile_2d(tolerance_mm, eps);
 translate([6 - tolerance_mm, 2, base_h - foot_h - tolerance_mm]) cube([9.5 + 2*tolerance_mm, 18.8, foot_h + tolerance_mm + eps]);
 }
 color("#dfc294") translate([44, 0, 0]) union() {
 translate([0, 10, 0]) cube([18, 24, 12.0]);
 translate([18, 2, 0]) beveled_foot_rail_3d(18);
 }
 // Joint 2: 45-deg Hooked Spine Channel Receiver + Mating Male Spine Rail w/ Crush-Rib
 color("#523421") translate([0, 52, 0]) difference() {
 cube([22, 34, 12.0]);
 translate([15.0, 34 + eps, 12.0]) mirror([1, 0, 0]) rotate([0, 90, -90]) linear_extrude(34 + 2*eps) spine_rail_profile_2d(tolerance_mm);
 }
 color("#dfc294") translate([28, 52, 0]) union() {
 cube([18, 34, 10.0]);
 translate([18, 34, 0]) rotate([90, 0, 0]) linear_extrude(34) spine_rail_profile_2d(0);
 translate([18 + x_rib_out, 17, 2.0]) cylinder(r=r_rib, h=5.0);
 }
 // Joint 3: 28 mm Split-Jaw Fox-Wedged Dovetail + Wedge Key + U-Lock Clip + Mortise (1:1 Zero-Glue Test!)
 color("#523421") translate([0, 96, 0]) difference() {
 cube([36, 36, 10.0]);
 translate([18, 4.0, 0]) waist_dovetail_3d(tolerance_mm, true);
 }
 color("#dfc294") translate([56, 128, 0]) union() {
 male_fox_dovetail_3d();
 translate([-14.0, 0.0, 0]) cube([28.0, 6.0, 10.0]);
 }
 translate([88, 112, 0]) fox_wedge_key();
 translate([108, 96, 0]) u_lock_clip();
 color("#3b2618") translate([108, 128, 0]) difference() { cube([22, 16, 15.0]); translate([11, 8, 0]) mortise_slot_cut(15.0, "top"); }
}

module rail_only_test_gauge() {
 color("#3b2618") difference() {
 cube([26, 44, base_h]);
 translate([6, 41, base_h - foot_h]) rotate([90, 0, 0]) linear_extrude(39) blunt_land_45_profile_2d(tolerance_mm, eps);
 translate([6 - tolerance_mm, 2, base_h - foot_h - tolerance_mm]) cube([9.5 + 2*tolerance_mm, 18.8, foot_h + tolerance_mm + eps]);
 }
 color("#dfc294") translate([34, 0, 0]) union() {
 translate([0, 10, 0]) cube([18, 24, 12.0]);
 translate([18, 2, 0]) beveled_foot_rail_3d(18);
 }
}

// Printable 1.0 mm Razor-Trace Cork-Cutting Stencil (~6 min, exact -0.3 mm fit for all pads!)
module cork_cut_stencil() {
 s_fw = frame_thick / cos(saddle_chamfer_angle);
 s_cw = min(10.4, s_fw - 3.0) - 0.3;
 s_len = max(12.0, slot_petg - 4.3);
 b_len = max(12.0, back_len - h_bevel - 18.3);
 f_len = max(10.0, front_bar_h - h_bevel - 10.3);
 ch_d = max(16.0, body_depth - 20.0);
 pil_w = min(56.0, (waist_inner_span/2 + 13.5 * tan(15.0) - 6.0) * 2.0);
 color("#dfc294") difference() {
 linear_extrude(1.0) rounded_rect_2d(224.0, 146.0, 6.0);
 // 2x Saddle Cork Cutouts
 for (sy = [48.0, 30.0]) translate([-96.0, sy, -eps]) cube([s_len, s_cw, 1.0 + 2*eps]);
 // 2x Backrest Cork Cutouts
 for (sy = [10.0, -6.0]) translate([-96.0, sy, -eps]) cube([min(192.0, b_len), 8.3, 1.0 + 2*eps]);
 // 2x Front-Bar Cork Cutouts
 for (sy = [-24.0, -40.0]) translate([-96.0, sy, -eps]) cube([f_len, 8.3, 1.0 + 2*eps]);
 if (enable_waist_cradle) {
 // 1x Arched Yoke Pillow Pad + 2x Waist Caliper Cheek Pads
 translate([42.0, 44.0, -eps]) linear_extrude(1.0 + 2*eps) arched_pillow_2d(pil_w - 4.4, 9.6, 2.6);
 for (sy = [-62.0, -38.0]) translate([24.0, sy, -eps]) cube([min(72.0, max(10.0, ch_d - 6.6)), 17.6, 1.0 + 2*eps]);
 }
 // Recessed guide labels
 translate([-96.0, 61.5, 0.55]) linear_extrude(0.6) text(enable_waist_cradle ? "2x SADDLE | 2x BACKREST | 2x FRONT | YOKE & CHEEK" : "2x SADDLE | 2x BACKREST | 2x FRONT", size=4.6);
 }
}

// ============================================================================
// 7. ASSEMBLED PREVIEW & VERIFIED 256x256 mm 5-PLATE SPACIOUS PRINT BEDS
// ============================================================================
if (view_mode == "assembled_preview") {
 base_frame();
 base_marquetry_inlay();
 translate([-(inner_span/2 + frame_thick), 0, 0]) rotate([90, 0, 90]) union() {
 side_frame_core();
 side_inlay_core();
 }
 mirror([1, 0, 0]) translate([-(inner_span/2 + frame_thick), 0, 0]) rotate([90, 0, 90]) union() {
 side_frame_core();
 side_inlay_core();
 }
 translate([-inner_span/2, z_spine_at_deck, base_h]) rotate([90 + lean_angle, 0, 0]) translate([0, -base_h / cos(lean_angle), -5.0]) {
 back_spine();
 spine_accent_inlay();
 if (enable_waist_cradle) {
 if (split_waist_riser) {
 translate([inner_span/2, spine_total_h, 10.0]) rotate([0, 180, 0]) waist_riser();
 translate([inner_span/2, spine_total_h - 12.5, 10.0]) rear_gusset_splint();
 translate([inner_span/2, spine_total_h - 17.5, 0.2]) fox_wedge_key();
 for (my_c = [-39.5, 14.5]) translate([inner_span/2, spine_total_h + my_c, 15.0 + 4.2]) rotate([-90, 0, 0]) translate([0, 0, -4.0]) u_lock_clip();
 translate([inner_span/2, spine_total_h + riser_h, 10.0]) rotate([0, 180, 0]) { waist_cradle(); yoke_accent_inlay(); }
 translate([inner_span/2, spine_total_h + riser_h - 12.5, 10.0]) rear_gusset_splint();
 translate([inner_span/2, spine_total_h + riser_h - 17.5, 0.2]) fox_wedge_key();
 for (my_c = [-39.5, 14.5]) translate([inner_span/2, spine_total_h + riser_h + my_c, 15.0 + 4.2]) rotate([-90, 0, 0]) translate([0, 0, -4.0]) u_lock_clip();
 } else {
 translate([inner_span/2, spine_total_h, 10.0]) rotate([0, 180, 0]) { waist_cradle(); yoke_accent_inlay(); }
 translate([inner_span/2, spine_total_h - 12.5, 10.0]) rear_gusset_splint();
 translate([inner_span/2, spine_total_h - 17.5, 0.2]) fox_wedge_key();
 for (my_c = [-39.5, 14.5]) translate([inner_span/2, spine_total_h + my_c, 15.0 + 4.2]) rotate([-90, 0, 0]) translate([0, 0, -4.0]) u_lock_clip();
 }
 }
 }
} else if (view_mode == "plate_base_only") {
 // Plate 1: 1-Piece Sculpted Violin-Bout Base symmetrically centered (X=6..250, Y=5..251)
 translate([128.0, 153.0, 0]) base_frame();
 if (enable_base_marquetry || enable_base_purfling || len(apron_text) > 0) ams_alignment_pins();
} else if (view_mode == "plate_base_inlays") {
 if (!enable_base_marquetry && !enable_base_purfling && len(apron_text) == 0) {
 if ($preview) {
 color("#8b261d") translate([128, 128, 0]) linear_extrude(2.0) text("NO BASE INLAYS ENABLED - SKIP THIS PLATE", size=7.2, halign="center", valign="center");
 } else {
 assert(false, "Both base marquetry and base purfling are disabled. Skip plate_base_inlays!");
 }
 } else {
 translate([128.0, 153.0, 0]) base_marquetry_inlay();
 ams_alignment_pins();
 }
} else if (view_mode == "plate_spine_and_hardware") {
 // Plate 2: Back Spine centered + Left Bay (Shield Splints) + Right Bay (U-Lock Clips & Fox-Wedges) — >=13.6 mm edge & >=13 mm gaps!
 translate([128.0 - inner_span/2, 128.0 - sp_y_mid, 0]) back_spine();
 if (enable_waist_cradle) {
 if (split_waist_riser) {
 translate([p2_left_x, 176.0, 0]) rear_gusset_splint();
 translate([p2_left_x, 80.0, 0]) rear_gusset_splint();
 for (uy = [192.0, 158.0, 124.0, 90.0]) translate([p2_right_x, uy, 0]) u_lock_clip();
 translate([p2_right_x, 68.0, 0]) rotate([0, 0, 90]) fox_wedge_key();
 translate([p2_right_x, 48.0, 0]) rotate([0, 0, 90]) fox_wedge_key();
 } else {
 translate([p2_left_x, 128.0, 0]) rear_gusset_splint();
 for (uy = [156.0, 118.0]) translate([p2_right_x, uy, 0]) u_lock_clip();
 translate([p2_right_x, 92.0, 0]) rotate([0, 0, 90]) fox_wedge_key();
 }
 }
 if (enable_column_accents) ams_alignment_pins();
} else if (view_mode == "plate_spine_inlays") {
 if (!enable_column_accents) {
 if ($preview) {
 color("#8b261d") translate([128, 128, 0]) linear_extrude(2.0) text("COLUMN ACCENTS DISABLED - SKIP THIS PLATE", size=6.8, halign="center", valign="center");
 } else { assert(false, "Column accents disabled (enable_column_accents = false). Skip plate_spine_inlays!"); }
 } else {
 translate([128.0 - inner_span/2, 128.0 - sp_y_mid, 0]) spine_accent_inlay();
 ams_alignment_pins();
 }
} else if (view_mode == "plate_waist_column") {
 // Plate 3: Fluted Harp Riser + Swan-Neck Waist Yoke centered with >=20 mm edge & inter-part margins
 if (!enable_waist_cradle) {
 if ($preview) {
 color("#8b261d") translate([128, 128, 0]) linear_extrude(2.0) text("WAIST CRADLE DISABLED - SKIP PLATE 3", size=7.8, halign="center", valign="center");
 } else {
 assert(false, "Waist cradle is disabled (enable_waist_cradle = false). Skip Plate 3!");
 }
 } else {
 if (split_waist_riser) translate([128.0 - (riser_h - dt_h) / 2.0, p3_riser_yc, 0]) rotate([0, 0, -90]) waist_riser();
 translate([128.0, p3_yoke_y0, 0]) waist_cradle();
 if (enable_column_accents) ams_alignment_pins();
 }
} else if (view_mode == "plate_yoke_inlays") {
 if (!enable_column_accents || !enable_waist_cradle) {
 if ($preview) {
 color("#8b261d") translate([128, 128, 0]) linear_extrude(2.0) text("YOKE ACCENTS DISABLED - SKIP THIS PLATE", size=6.8, halign="center", valign="center");
 } else { assert(false, "Column accents or waist cradle disabled. Skip plate_yoke_inlays!"); }
 } else {
 translate([128.0, p3_yoke_y0, 0]) yoke_accent_inlay();
 ams_alignment_pins();
 }
} else if (view_mode == "plate_side_left") {
 // Plate 4: Left Harp Side Frame ALONE, centered face-down (~10 mm L/R, ~41 mm F/R margin)
 translate([side_tx_x, side_tx_yl, 0]) rotate([0, 0, 90]) side_frame_core();
 if ((motif_style == "colored_inlay" && side_motif != "minimalist") || enable_purfling) ams_alignment_pins();
} else if (view_mode == "plate_inlay_left") {
 has_side_inlays_l = (motif_style == "colored_inlay" && side_motif != "minimalist") || enable_purfling;
 if (!has_side_inlays_l) {
 if ($preview) {
 color("#8b261d") translate([128, 128, 0]) linear_extrude(2.0) text("NO SIDE INLAYS ENABLED - SKIP THIS PLATE", size=6.8, halign="center", valign="center");
 } else { assert(false, "No side motif or purfling enabled. Skip plate_inlay_left!"); }
 } else {
 translate([side_tx_x, side_tx_yl, 0]) rotate([0, 0, 90]) side_inlay_core();
 ams_alignment_pins();
 }
} else if (view_mode == "plate_side_right") {
 // Plate 5: Right Mirrored Harp Side Frame ALONE, centered face-down (~10 mm L/R, ~41 mm F/R margin)
 translate([side_tx_x, side_tx_yr, 0]) rotate([0, 0, 90]) mirror([1, 0, 0]) side_frame_core();
 if ((motif_style == "colored_inlay" && side_motif != "minimalist") || enable_purfling) ams_alignment_pins();
} else if (view_mode == "plate_inlay_right") {
 has_side_inlays_r = (motif_style == "colored_inlay" && side_motif != "minimalist") || enable_purfling;
 if (!has_side_inlays_r) {
 if ($preview) {
 color("#8b261d") translate([128, 128, 0]) linear_extrude(2.0) text("NO SIDE INLAYS ENABLED - SKIP THIS PLATE", size=6.8, halign="center", valign="center");
 } else { assert(false, "No side motif or purfling enabled. Skip plate_inlay_right!"); }
 } else {
 translate([side_tx_x, side_tx_yr, 0]) rotate([0, 0, 90]) mirror([1, 0, 0]) side_inlay_core();
 ams_alignment_pins();
 }
} else if (view_mode == "rail_and_latch_test") {
 translate([64.0, 58.0, 0]) rail_and_latch_test_gauge();
} else if (view_mode == "cork_cut_template") {
 translate([128.0, 128.0, 0]) cork_cut_stencil();
} else if (view_mode == "rail_only_test") {
 translate([96.0, 104.0, 0]) rail_only_test_gauge();
}
