using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Lang;
using Toybox.Activity;
using Toybox.Application;

class MinimalistGearsField extends WatchUi.DataField {

    // Constructor
    function initialize() {
        DataField.initialize();
    }
    
    // Update the display
    function onUpdate(dc) {
        // Clear the display
        dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_BLACK);
        dc.clear();
        
        // Draw gear information display
        drawGearInfo(dc);
    }
    
    // Draw only the current gear values as large text.
    function drawGearInfo(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();

        var backgroundColor = getBackgroundColor();
        var textColor = Graphics.COLOR_BLACK;
        if (backgroundColor == Graphics.COLOR_BLACK) {
            textColor = Graphics.COLOR_WHITE;
        }

        dc.setColor(textColor, backgroundColor);
        dc.clear();

        var frontText = "-";
        var rearText = "-";

        var info = Activity.getActivityInfo();
        if (info has :frontDerailleurIndex && info.frontDerailleurIndex != null) {
            frontText = info.frontDerailleurIndex + "";
        }
        if (info has :rearDerailleurIndex && info.rearDerailleurIndex != null) {
            rearText = info.rearDerailleurIndex + "";
        }

        var separator = " / ";
        var fontOptions = [
            Graphics.FONT_NUMBER_HOT, Graphics.FONT_LARGE,
            Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_MEDIUM,
            Graphics.FONT_NUMBER_MILD, Graphics.FONT_SMALL,
            Graphics.FONT_XTINY
        ] as Lang.Array<Graphics.FontType>;
        var availableWidth = width - 8;
        var availableHeight = height - 4;
        var selectedFont = Graphics.FONT_XTINY;
        var selectedWidth = 0;
        var selectedFrontWidth = 0;
        var selectedSeparatorWidth = 0;
        var largestHeight = 0;

        for (var i = 0; i < fontOptions.size(); i++) {
            var candidate = fontOptions[i];
            var frontDimensions = dc.getTextDimensions(frontText, candidate);
            var rearDimensions = dc.getTextDimensions(rearText, candidate);
            var separatorDimensions = dc.getTextDimensions(separator, Graphics.FONT_MEDIUM);
            var candidateWidth = frontDimensions[0] + separatorDimensions[0] +
                                 rearDimensions[0];
            var candidateHeight = frontDimensions[1];
            if (rearDimensions[1] > candidateHeight) {
                candidateHeight = rearDimensions[1];
            }
            var totalHeight = candidateHeight;
            if (separatorDimensions[1] > totalHeight) {
                totalHeight = separatorDimensions[1];
            }

            if (candidateWidth <= availableWidth &&
                totalHeight <= availableHeight &&
                (candidateHeight > largestHeight ||
                 (candidateHeight == largestHeight && candidateWidth < selectedWidth))) {
                selectedFont = candidate;
                selectedWidth = candidateWidth;
                selectedFrontWidth = frontDimensions[0];
                selectedSeparatorWidth = separatorDimensions[0];
                largestHeight = candidateHeight;
            }
        }

        if (largestHeight > 0) {
            var left = (width - selectedWidth) / 2;
            var textFlags = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
            dc.drawText(left + selectedFrontWidth / 2, height / 2, selectedFont,
                        frontText, textFlags);
            dc.drawText(left + selectedFrontWidth + selectedSeparatorWidth / 2,
                        height / 2, Graphics.FONT_MEDIUM, separator, textFlags);
            dc.drawText(left + selectedFrontWidth + selectedSeparatorWidth +
                        (selectedWidth - selectedFrontWidth - selectedSeparatorWidth) / 2,
                        height / 2, selectedFont, rearText, textFlags);
        }
    }
}