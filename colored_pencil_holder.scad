/* Multi-tiered pencil container with lid.
   David O'Connor 9 August 2026
   Default parameters will provide holes for 60 pencils.
*/

// Hole Diameter
holeDiam = 8;
// Margin around holes, relative to hole diameter
holeMarginFraction = 0.25;
// Hole depth
holeDepth = 50;
// Length of longest pencil
pencilLength = 190;
// Thickness of side wall
wallThickness = 5;
// Thickness of top and bottom
topBottomThickness = 2;
// Height between tiers
stepHeight = 20;
// Diameter of the top tier
topTierDiam = 50;
// True to add hole to the center
centerHole = false;
// True to include a lid
includeLid = true;
// True to orient lid for printing
orientLid = true;
// Gap between lid and main body
fitClearance = 0.12;
// Add a diamond texture to the outside surface

/*[Hidden]*/
// Small value to avoid overlapping faces 
eps = 0.01;
// Hole resolution
holeFn = 64;
// Body and lid resolution
bodyFn = 180;

///////////////////////////////////////////////////////////////////////////////

// Generate main body polygon for rotate_extrude()
x0 = 0;
x1 = 0.5*topTierDiam;
x2 = x1;
x3 = x2 + holeDiam + 2*holeDiam*holeMarginFraction;
x4 = x3;
x5 = x4 + holeDiam + 2*holeDiam*holeMarginFraction + 0.5*wallThickness - 
    0.5*fitClearance;
x6 = x5;
x7 = x4 + holeDiam + 2*holeDiam*holeMarginFraction + wallThickness;
x8 = x7;
x9 = 0;
y9 = 0;
y8 = y9;
y7 = y8 + topBottomThickness + holeDepth - stepHeight;
y6 = y7;
y5 = y6 + stepHeight;
y4 = y5;
y3 = y4 + stepHeight;
y2 = y3;
y1 = y2 + stepHeight;
y0 = y1;
MainBodyPolygon = [
    [x0, y0], 
    [x1, y1], 
    [x2, y2], 
    [x3, y3], 
    [x4, y4], 
    [x5, y5], 
    [x6, y6], 
    [x7, y7], 
    [x8, y8], 
    [x9, y9]
    ];

// Generate the radii of the hole patterns and respective z-coordinates
R = [0.5*topTierDiam - 0.5*holeDiam - holeMarginFraction*holeDiam,
     0.5*(x2+x3),
     x4 + 0.5*holeDiam + holeMarginFraction*holeDiam, 
     0.5*topTierDiam - 1.5*holeDiam*(1+1.5*holeMarginFraction)];
Z = [y1, y3, y5, y1];

// Number of holes per tier
N = [for(i=[0:3]) let (a=0.5*holeDiam*(1+holeMarginFraction), 
                       alpha=2*asin(a/R[i])) 
                  floor(360/alpha)];

// If inner ring on top can't fit, the "N" will be a NaN.  Change a NaN to a 0.
// The rest of the code doesn't seem to complain about the NaN.
totalHoles = N[0]+N[1]+N[2] + (N[3] != N[3] ? 0 : N[3]);

echo(str("\n\n*** ", totalHoles, " Total Holes ***\n\n"));

difference() {
    rotate_extrude($fn=bodyFn)polygon(MainBodyPolygon);
    union() {
        for (i=[0:3]) {
            MakeHolePattern(holeDiam, holeDepth, R[i], N[i], Z[i]);
        }
        if (centerHole) {
            MakeHolePattern(holeDiam, holeDepth, 0, 1, Z[0]);
        }
    }
}

module MakeHolePattern(diam, depth, patternRadius, numberOfHoles, topCoordinate) {
    for (i=[0:numberOfHoles-1]) {
        angle = 360 / numberOfHoles * i;
        translate([patternRadius*cos(angle), 
                   patternRadius*sin(angle), 
                   topCoordinate-depth]) {
            cylinder(d=diam, h=depth+eps, center=false, $fn=holeFn);
        }
    } 
}

if (includeLid) {
    x10 = 0;
    x11 = x7;
    x12 = x11;
    x13 = x11-0.5*wallThickness + 0.5*fitClearance;
    x14 = x13;
    x15 = x4+holeDiam + 2*holeDiam*holeMarginFraction;
    x16 = x15;
    x17 = 0;

    y10 = y0-holeDepth+pencilLength+topBottomThickness;
    y11 = y10;
    y12 = y7;
    y13 = y12;
    y14 = y4;
    y15 = y14;
    y16 = y0-holeDepth+pencilLength;
    y17 = y16;

    LidPolygon = [
        [x10, y10], 
        [x11, y11], 
        [x12, y12], 
        [x13, y13], 
        [x14, y14], 
        [x15, y15], 
        [x16, y16], 
        [x17, y17]
        ];

    if (orientLid) {
        // Orient the lid for printing
        translate([2.2*x8, 0, 0]) {
            rotate([180, 0, 0]) {
                translate([0, 0, -y10]) {
                    rotate_extrude($fn=bodyFn) {
                        polygon(LidPolygon);
                    }
                }
            }
        }
    } else {
        // Orient to check fit clearance
        translate([0, 0, fitClearance]) {
            rotate_extrude($fn=bodyFn) {
                polygon(LidPolygon);
            }
        }
    }
}
