// ============================================================
// Grid Stitching → Z-Stack Assembler  (with per-slice saving)
// Fiji macro — type: Filename defined position
// File pattern: stack_z###_{y}x{x}_L470_refl.tif
// ============================================================

// --- USER SETTINGS ---
var inputDir   = "/Users/.../4x4OV_stack_stack_31/";
var outputDir  = "/Users/.../stitched_output/TX007g4_refl/";
var zStart     = 0;    // <-- SET YOUR FIRST Z INDEX
var zEnd       = 30;   // <-- SET YOUR LAST Z INDEX
var prefix     = "stack_z";
var suffix     = "_L470_refl.tif";
var seriesName = "FinalStack";
// ---------------------

// Create output directory if it doesn't exist
if (!File.exists(outputDir)) {
    File.makeDirectory(outputDir);
    print("Created output directory: " + outputDir);
}

setBatchMode(true);
var stackID = 0;

for (var z = zStart; z <= zEnd; z++) {

    var zStr = IJ.pad(z, 3);
    var pattern = prefix + zStr + "_{y}x{x}" + suffix;
    print("Processing Z = " + zStr + " ...");

    run("Grid/Collection stitching",
        "type=[Filename defined position] " +
        "order=[Defined by filename         ] " +
        "grid_size_x=4 " +
        "grid_size_y=4 " +
        "tile_overlap=1 " +
        "first_file_index_x=0 " +
        "first_file_index_y=0 " +
        "directory=[" + inputDir + "] " +
        "file_names=[" + pattern + "] " +
        "output_textfile_name=TileConfiguration_z" + zStr + ".txt " +
        "fusion_method=[Linear Blending] " +
        "regression_threshold=0.30 " +
        "max/avg_displacement_threshold=2.50 " +
        "absolute_displacement_threshold=3.50 " +
        "computation_parameters=[Save memory (but be slower)] " +
        "image_output=[Fuse and display]"
    );

    // Rename so each slice has a unique, predictable title
    rename("slice_z" + zStr);

    // Save the stitched slice as its own TIFF
    var slicePath = outputDir + "stitched_z" + zStr + ".tif";
    saveAs("Tiff", slicePath);
    // After saveAs the window title becomes the filename — rename back
    rename("slice_z" + zStr);
    print("  Saved: " + slicePath);
}

// --- Assemble all slices into a single stack via concatenation ---
print("Assembling final stack...");

// Build the image list string for Concatenate
var imageList = "";
for (var z = zStart; z <= zEnd; z++) {
    var zStr = IJ.pad(z, 3);
    imageList += "image" + (z - zStart + 1) + "=[slice_z" + zStr + "] ";
}

run("Concatenate...", "  open " + imageList);
rename(seriesName);

// Save the complete Z-stack
setBatchMode("exit and display");
var stackPath = outputDir + seriesName + ".tif";
saveAs("Tiff", stackPath);
print("=== Done! Final stack saved to: " + stackPath);