use<threads.scad>

// Measured dimensions
penRefillHeight01 = 124;
penRefillDiameter01 = 9.5;
combBinderID = 11.5;

penRefillHeight02 = 14.75;
penRefillDiameter02 = 8.7;

penRefillHeight03 = 6.5;
penRefillDiameter03d1 = 7.75;
penRefillDiameter03d2 = 3.1;

penRefillHeight04 = 0;
penRefillDiameter04d1 = 0;
penRefillDiameter04d2 = 0;

penRefillHeight05 = 2;
penRefillDiameter05 = 2.25;

// Adjustable dimensions
slopFactor = 0.25;
threadSlopFactor = 0.5;
penThreadOuterDiameter = 17;
penThreadLength = 10;
capOuterDiameter = 23;
threadPitch = 2.25;
elephantFootFactor = 0.5;
additionalPenClearance = 5;
capThickness = 2;
threadThicknessEstimate = 3.5;

// Calculated dimensions
//radius = /2;
inchesToMillimeters = 1/25.4;
millimetersToInches = 25.4;
cumulativePenRefillHeight01 = 0;
cumulativePenRefillHeight02 = penRefillHeight01;
cumulativePenRefillHeight03 = cumulativePenRefillHeight02 + penRefillHeight02;
cumulativePenRefillHeight04 = cumulativePenRefillHeight03 + penRefillHeight03;
cumulativePenRefillHeight05 = cumulativePenRefillHeight04 + penRefillHeight04;

// Visibility variables
$fn = 60;
cutawayView = 1;
slimPenCap = 1;

penBodyVis = 1;
penCapVis = 0;
smallSidePrintable = 1;

rotationMax = 40*2;
rotationOffset = 100+0;
//$vpr = [80,0,if($t<0.5)(rotationMax*$t + rotationOffset)else(rotationMax*(1-$t) + rotationOffset)];

if(penBodyVis){
    color("CornflowerBlue"){
//        render()difference(){
        difference(){
            penBody();
            translate([0,0,-0.0005]){
                penRefillBlank();
            }
        }
    }
}
if(penCapVis){
    color("LightGreen"){
        translate([0,25,0]){
//            render()penCap();
            difference(){
                penCap();
                if(slimPenCap){
                    translate([0,capOuterDiameter/2 + penThreadOuterDiameter/2 - threadThicknessEstimate,0]){
                        cube([capOuterDiameter, capOuterDiameter, (penThreadLength + capThickness)*3], center=true);
                    }
                }
            }
        }
    }
}

module penCap(){
    difference(){
        if(1){
            cylinder(penThreadLength + capThickness, d = capOuterDiameter, $fn = 6, center=false);
            translate([0,0,penThreadLength]){
//                sphere(d=capOuterDiameter);
            }
        }
        ScrewThread(penThreadOuterDiameter+threadSlopFactor, penThreadLength, pitch=threadPitch, tooth_angle=30, tolerance=threadSlopFactor, tip_height=0, tooth_height=0, tip_min_fract=0);
        if(cutawayView && $preview){
            translate([capOuterDiameter/2,0,0]){
                cube([capOuterDiameter, capOuterDiameter, capOuterDiameter*6], center=true);
            }
        }
        cylinder(penThreadLength*2, d = penThreadOuterDiameter - 2.5, center=true);
    }
}

module penBody(){
    difference(){
        if(1){
            cylinder(cumulativePenRefillHeight03, d = combBinderID, center=false);
            translate([0,0,cumulativePenRefillHeight03]){
                cylinder(combBinderID-additionalPenClearance, combBinderID/2, combBinderID/4, center=false);
//                sphere(d=combBinderID);
            }
            if(!smallSidePrintable){
                ScrewThread(penThreadOuterDiameter-threadSlopFactor, penThreadLength, pitch=threadPitch, tooth_angle=30, tolerance=-threadSlopFactor, tip_height=0, tooth_height=0, tip_min_fract=0);
            }
            // Add a small disc to the bottom so this can print directly on a resin printer's platen
            translate([0,0,-elephantFootFactor]){
                difference(){
                    cylinder(elephantFootFactor, d = combBinderID - elephantFootFactor*2);
                    cylinder(elephantFootFactor*3, d = penRefillDiameter01 + elephantFootFactor*2, center=true);
                }
            }
        }
        if(cutawayView && $preview){
            translate([combBinderID,0,0]){
                cube([combBinderID*2, combBinderID*2, cumulativePenRefillHeight05*3], center=true);
            }
        }
        if(smallSidePrintable){
            translate([0,0,-cumulativePenRefillHeight05/2 + cumulativePenRefillHeight02 - 15]){
                cube([combBinderID*2, combBinderID*2, cumulativePenRefillHeight05], center=true);
            }
            translate([0,combBinderID + penRefillDiameter01/2,0]){
                #cube([combBinderID*2, combBinderID*2, cumulativePenRefillHeight05*2], center=true);
            }
        }
        difference(){
            cylinder(penThreadLength, d = capOuterDiameter, center=false);
            cylinder(penThreadLength, d = capOuterDiameter * 0.790, center=false);
        }

    }
}

module penRefillBlank(){
    translate([0,0,cumulativePenRefillHeight01]){
        cylinder(penRefillHeight01, d = penRefillDiameter01 + slopFactor, center=false);
    }
    translate([0,0,cumulativePenRefillHeight02]){
        cylinder(penRefillHeight02, d = penRefillDiameter02 + slopFactor, center=false);
    }
    translate([0,0,cumulativePenRefillHeight03]){
        cylinder(penRefillHeight03, d1=(penRefillDiameter03d1 + slopFactor), d2 = (penRefillDiameter03d2 + slopFactor), center=false);
    }
    translate([0,0,cumulativePenRefillHeight04]){
        cylinder(penRefillHeight04, d1=(penRefillDiameter04d1 + slopFactor), d2 = (penRefillDiameter04d2 + slopFactor), center=false);
    }
    translate([0,0,cumulativePenRefillHeight05]){
        cylinder(penRefillHeight05-penRefillDiameter05, d = penRefillDiameter05 + slopFactor, center=false);
    }
    translate([0,0,cumulativePenRefillHeight05 + penRefillHeight05 - penRefillDiameter05]){
        cylinder(penRefillDiameter05, d1 = penRefillDiameter05 + slopFactor, d2 = 0, center=false);
    }
    echo("Total Height = ", cumulativePenRefillHeight05 + penRefillHeight05);
    echo("Height minus pen tip = ", cumulativePenRefillHeight05);
}