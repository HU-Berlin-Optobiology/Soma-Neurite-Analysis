
//Attention: This macro overwrites directories and data 
//Please pay attention on your channel settings (LC3 is claimed as 561) and prominence settings (line 19 and 89)  
//Please pay attention on your enlargment settings
//Function analysis for Soma ROIs
//User Input
///////////////////////////////////////////////////////////////////////////
name = "example1";  // Passe den Dateinamen an
///////////////////////////////////////////////////////////////////////////////////////
function processProjection(projectionName, outputSuffix, SomaNumber) {
	for (soma = 0; soma < SomaNumber; soma++) {
	    // Bild aktivieren
	    selectWindow(projectionName);
	    roiManager("select", soma);
	    Stack.setPosition(lc3chan, 0, 0);
	    if (soma>0) {
	    	run("Invert LUT"); //To redo the invert from soma step before
	    }
	
	
	    // Maxima im gewählten Kanal finden und manuell korrigieren
	    setTool("multipoint");
	    run("Find Maxima...", "prominence=80 output=[Point Selection]");
	    run("Invert LUT");
	    waitForUser("Correct ROIs if required on " + outputSuffix + " projection");
	    roiManager("Add");  // ROI 1 als multipoint
	
	    // ROI vergrößern und zentrieren
	    roiManager("Select", SomaNumber-1+1);
	    run("Enlarge...", "enlarge=0.10");  // Radius in µm
	    roiManager("Add");  // ROI 2 als Kreise
	
	    roiManager("Show All");
	    waitForUser("Are ROIs correctly centered? Otherwise kill script!");
	
	    roiManager("Select", SomaNumber-1+2);
	    roiManager("Split");
	
	    // Alle ROIs speichern
	    roiManager("Save", SaveDir + "selected by channel " + channel + "_" + name + "_soma_" + soma + "_" + outputSuffix + "_RoiSet.zip");
	
	    // Einzelne ROIs nacheinander auswerten
	    // Meassure soma ROI
	    roiManager("Deselect");
	    roiManager("Select", soma);
	    roiManager("Measure");
	    selectWindow("Results");
	    saveAs("Measurements", SaveDir + "LC3_" + name + "_soma_" + soma + "_"  + outputSuffix + "_Area.csv");
	    close("Results");
	    
	    // Get amount of points detected with "Find Maxima"
	    roiManager("select", SomaNumber-1+1);
	    roiManager("measure");
	    saveAs("Measurements", SaveDir + "LC3_" + name + "_soma_" + soma + "_" + outputSuffix + "_counts.csv");
	    run("Clear Results");
	    
	    // Mehrfachpunktanzahl speichern
	    // Measure all individual enlarged points from "Find Maxima" command
		nROIs = roiManager("count");
	    array = newArray(nROIs-SomaNumber-2);
	    for (k = 0; k < nROIs-SomaNumber-2; k++) {
	        array[k] = k+SomaNumber+2;
	    }
	    roiManager("Select", array); // smaller than amount of points detected 
	    roiManager("measure");
	    roiManager("select", SomaNumber-1+2); // All multipoints at once? (ROI before the split)
	    roiManager("measure");
	    saveAs("Measurements", SaveDir + "LC3_" + name + "_soma_" + soma + "_" + outputSuffix + "_results.csv"); 
	    close("Results");
	   
	    //alle ROis außer den somata löschen
	    roiManager("Deselect");
	    nROIs = roiManager("count");
	    ar = newArray(nROIs-SomaNumber);
		for (i = 0; i < nROIs-SomaNumber; i++) {  // Run until amount of ROIs minus amount of somata
		    ar[i]=i+SomaNumber;  // Select ROI at amount of somata to skip them
		}
		roiManager("select", ar);
		roiManager("delete");
	    // Ergebnisse schließen
	    close("Log");
	}
}
// Funktion um Neuriten auszuwerten
function NeuritesAnalysis(projectionName, outputSuffix, SomaNumber, Invert) { 
	selectWindow(projectionName);
	roiManager("select", roiManager("count")-1); // last roi position (only neurites)
	Stack.setPosition(lc3chan,1,1);
	if (Invert==true) {
		run("Invert LUT");
	}
	setTool("multipoint");
	run("Find Maxima...", "prominence=80 output=[Point Selection]");
	run("Invert LUT");
	waitForUser("Correct ROIs if required");  
	roiManager("Add"); //roi 1 multipoint
	
	//split and enlarge
	roiManager("select", roiManager("count")-1); // last entry (multipoint)
	run("Enlarge...", "enlarge=0.10"); //this is radius in µm, needs properly scaled image
	roiManager("Add"); //roi 2 circles
	
	roiManager("Show All");
	waitForUser("Are Rois correctly centered? Otherwise kill script!");
	
	roiManager("select", roiManager("count")-1); //lastly added ROI (enlarged circles)
	roiManager("split");
	
    // Alle ROIs speichern
    roiManager("Save", SaveDir + "selected by channel " + channel + "_" + name + "_neurites_" + outputSuffix + "_RoiSet.zip");
    
	//measure area of neurites
	roiManager("deselect");
	roiManager("select", SomaNumber+2);//index depending on #soma --> SomaNumber+all+soma_neuritesoverlap+neurites+neurites only
	roiManager("measure");
	selectWindow("Results");
	saveAs("Measurements", SaveDir + "LC3_" + name + "_neurites_" + outputSuffix + "_Area.csv");
	close("Results");
	
	//Get number of points detected with "Find Maxima" command
	roiManager("select", SomaNumber+3);//TODO check whether 5 is correct
	roiManager("measure");
    saveAs("Measurements", SaveDir + "LC3_" + name + "_neurites_" + outputSuffix + "_counts.csv");
    run("Clear Results");
	
	//measure all individual enlarged circles
	count = roiManager("count");
	ar = newArray(count-SomaNumber-5);
	for (k=0;k<count-SomaNumber-5;k++) { //TODO figure out x
		ar[k] = k+SomaNumber+5;
	}
	roiManager("select", ar);
	roiManager("measure");
	roiManager("select", SomaNumber+5-1); //Roi before the split
	roiManager("measure");
	saveAs("Measurements", SaveDir + "LC3_" + name + "_neurites_" + outputSuffix + "_results.csv"); 
    close("Results");
    
    //Delete all ROIs generated inside this function (to keep all until "neurites only")
	roiManager("deselect");
    nROIs = roiManager("count");
    ar = newArray(nROIs-SomaNumber-3);
	for (i = 0; i < nROIs-SomaNumber-3; i++) {  // Run until amount of ROIs minus amount of somata
	    ar[i]=i+SomaNumber+3;  // Select ROI at amount of somata to skip them
	}
	roiManager("select", ar);
	roiManager("delete");
}



// Schließt alle Ergebnisse und ROI-Manager, falls sie geöffnet sind
if (isOpen("Results")) {
    selectWindow("Results");
    run("Close");
}
if (isOpen("ROI Manager")) {
    selectWindow("ROI Manager");
    run("Close");
}



// Setze die erforderlichen Messparameter
run("Set Measurements...", "area mean standard integrated stack display redirect=None decimal=3");

// Nutzer-Eingaben
dir = getDirectory("Choose folder from where to load images");
saveFolder = getString("Enter name for folder where results will be saved to:", "SaveFolder");
SaveDir = dir + "/" + saveFolder + "/";
File.makeDirectory(SaveDir);
x = getNumber("Select image number file-x", 1);


lc3chan = getNumber("What is your lc3-channel? (1,2,3)", 1);
MAPch = getNumber("What is your MAP2-channel? (1,2,3)", 1);

// Bild öffnen
open(dir + name + x + ".companion.ome");
run("Set Scale...", "distance=1 known=0.065 unit=µm");
rename(name + x);

// Average Projection erstellen
Stack.getDimensions(width, height, channels, slices, frames);
middle = Math.round(slices / 2);
Stack.setPosition(MAPch, middle, 1);
waitForUser("Go to nicest focal plane. THEN press OK");
Stack.getPosition(channel, slice, frame);
start = slice - 2;
end = slice + 2;
selectImage(name+x);
run("Z Project...", "start=" + start + " stop=" + end + " projection=[Average Intensity]");
Stack.setPosition(lc3chan,1,1);
run("Grays");


print("Average projection from " + start + " to " + end);
saveAs("Tiff", SaveDir + name + x + "_avg.tif");

// Max projection --> split into single channels
// Save Channel 2 max projection
selectImage(name+x);
run("Z Project...", "projection=[Max Intensity]");
run("Split Channels");
selectImage("C1-MAX_"+name+x);
run("Grays");

print("Maximum projection for channel 1");
saveAs("Tiff", SaveDir + name + x + "_max_Ch1.tif");

// Save Channel 1 max projection
selectImage("C2-MAX_"+name + x);
run("Grays");

print("Maximum projection for channel 2");
saveAs("Tiff", SaveDir + name + x + "_max_Ch2.tif");

// Save Channel 1 max projection
selectImage("C3-MAX_"+name + x);
run("Grays");

print("Maximum projection for channel 3");
saveAs("Tiff", SaveDir + name + x + "_max_Ch3.tif");


// ROI für Analyse setzen
setTool("polygon");
selectImage(name+x+"_max_Ch"+MAPch+".tif");
run("Enhance Contrast", "saturated=0.35");
SomaNr = 0;
AddSoma = true;
while (AddSoma==true) {
	run("Select None");
	waitForUser("Draw soma ROI");
	size = Roi.size;
	if (size==0){
		waitForUser("Draw soma ROI");
		size=Roi.size;
	}
	else if (size>0) {
		roiManager("add");
		roiManager("select", SomaNr);
		SomaNr = SomaNr+1;
		roiManager("rename", "soma"+SomaNr);
		AddSoma = getBoolean("Add another Soma?");
	}
}

// Verarbeitung der Average Projection
processProjection(name + x + "_avg.tif", "avg", SomaNr);

// Verarbeitung der Maximum Projection (mit invertierter LUT)
processProjection(name + x + "_max_Ch"+lc3chan+".tif", "max", SomaNr);

// if more than one soma, need to combine them all into single roi
if (SomaNr>1) {
	ar = newArray(SomaNr);
	for (i = 0; i < SomaNr; i++) {
	ar[i]=i; // generating all soma indices
	}
	roiManager("select", ar);
	roiManager("or"); //combining individual soma roi into one
	SomaNr = SomaNr+1;
	roiManager("add");
	roiManager("select", roiManager("count")-1); // selecting last entry
	roiManager("remove channel info");
	roiManager("rename", "AllSoma");
	
}
// if only one soma was drawn
else if (SomaNr==1) {
	roiManager("Select", 0); // select soma roi
	roiManager("Remove Channel Info");
	roiManager("Rename", "soma");
}
// failsafe if no roi available for some reason
else if (SomaNr<1){
	print("No soma ROI available, killing script");
	exit;
}

// Zusätzliche Verarbeitung der Maximalprojektion für Kanal 3
selectImage(name + x + "_max_Ch"+MAPch+".tif");
run("Select None");
run("Duplicate...", "title=a");
selectWindow("a");
run("Duplicate...", "title=b");
selectWindow("a");
run("Threshold...");
run("Gaussian Blur...", "sigma=2");
setThreshold(250, 65535, "raw");
waitForUser("Adjust threshold for detection");
setOption("BlackBackground", true);
run("Convert to Mask");
close("Threshold");
run("Create Selection");
selectWindow("b");
run("Restore Selection");
setTool("brush");
call("ij.gui.Toolbar.setBrushSize", 50);
waitForUser("Correct ROI, then click ok.");
roiManager("Add"); // the "all" roi
roiManager("select", roiManager("count")-1); // last entry
roiManager("Rename", "all")


// Soma und Neuriten trennen
ar = newArray(2); // we want to select two items from roi
j=0;
for (i = 1; i < 3; i++) {
	ar[j]=roiManager("count")-i; // to get the last i items
	j=j+1;
}
roiManager("Select", ar);  // Soma und Neuriten-ROIs auswählen
roiManager("AND");  // Überschneidung berechnen
roiManager("Add");
roiManager("select", roiManager("count")-1);
roiManager("Rename", "soma_neuritesoverlap");

// select soma-neurite-overlap and all and remove overlap
ar = newArray(2); // we want to select two items from roi
j=0;
for (i = 1; i < 3; i++) {
	ar[j]=roiManager("count")-i; // to get the last i items
	j=j+1;
}
roiManager("Select", ar);
roiManager("XOR");
roiManager("Add");
roiManager("select", roiManager("count")-1);
roiManager("Rename", "neurites only");

//apply function to images to analyze in avg
NeuritesAnalysis(name + x + "_avg.tif", "avg", SomaNr, 1);

//apply function to images to analyze in max
NeuritesAnalysis(name + x + "_max_Ch"+lc3chan+".tif", "max", SomaNr, 1);
close("*");
