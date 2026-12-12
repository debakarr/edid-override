// Draws the EDID Override app icon as a 1024x1024 PNG.
// Build and run with `make icon`.

#import <AppKit/AppKit.h>

static NSColor *RGB(CGFloat r, CGFloat g, CGFloat b) {
    return [NSColor colorWithSRGBRed:r / 255.0 green:g / 255.0 blue:b / 255.0 alpha:1];
}

static NSBezierPath *Rounded(NSRect rect, CGFloat radius) {
    return [NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius];
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 2) {
            fprintf(stderr, "usage: make-icon <out.png>\n");
            return 2;
        }
        const NSInteger size = 1024;
        NSBitmapImageRep *rep = [[NSBitmapImageRep alloc]
            initWithBitmapDataPlanes:NULL pixelsWide:size pixelsHigh:size bitsPerSample:8
                     samplesPerPixel:4 hasAlpha:YES isPlanar:NO
                      colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
        [NSGraphicsContext saveGraphicsState];
        NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];

        // Background tile with the standard macOS icon margin and drop shadow.
        NSRect tile = NSMakeRect(100, 100, 824, 824);
        NSShadow *shadow = [NSShadow new];
        shadow.shadowColor = [NSColor colorWithWhite:0 alpha:0.35];
        shadow.shadowBlurRadius = 28;
        shadow.shadowOffset = NSMakeSize(0, -12);
        [NSGraphicsContext saveGraphicsState];
        [shadow set];
        [RGB(20, 24, 48) setFill];
        [Rounded(tile, 185) fill];
        [NSGraphicsContext restoreGraphicsState];

        NSGradient *background = [[NSGradient alloc]
            initWithStartingColor:RGB(44, 58, 120) endingColor:RGB(16, 20, 42)];
        [background drawInBezierPath:Rounded(tile, 185) angle:-90];

        // Monitor stand.
        [RGB(150, 160, 190) setFill];
        [Rounded(NSMakeRect(470, 300, 84, 110), 10) fill];
        [Rounded(NSMakeRect(372, 270, 280, 40), 20) fill];

        // Ultrawide monitor: bezel, then screen.
        NSRect bezel = NSMakeRect(170, 390, 684, 320);
        [RGB(225, 230, 245) setFill];
        [Rounded(bezel, 34) fill];
        NSRect screen = NSInsetRect(bezel, 22, 22);
        NSGradient *screenGradient = [[NSGradient alloc]
            initWithColorsAndLocations:RGB(0, 196, 220), 0.0, RGB(40, 120, 255), 0.55,
                                       RGB(120, 70, 240), 1.0, nil];
        [screenGradient drawInBezierPath:Rounded(screen, 16) angle:-20];

        // Resolution brackets in the screen corners.
        [[NSColor colorWithWhite:1 alpha:0.9] setStroke];
        CGFloat inset = 34, arm = 56;
        NSRect frame = NSInsetRect(screen, inset, inset);
        NSPoint corners[4] = {
            {NSMinX(frame), NSMinY(frame)}, {NSMaxX(frame), NSMinY(frame)},
            {NSMinX(frame), NSMaxY(frame)}, {NSMaxX(frame), NSMaxY(frame)},
        };
        for (int i = 0; i < 4; i++) {
            NSPoint c = corners[i];
            CGFloat dx = (i % 2 == 0) ? arm : -arm;
            CGFloat dy = (i < 2) ? arm : -arm;
            NSBezierPath *path = [NSBezierPath bezierPath];
            path.lineWidth = 16;
            path.lineCapStyle = NSLineCapStyleRound;
            path.lineJoinStyle = NSLineJoinStyleRound;
            [path moveToPoint:NSMakePoint(c.x + dx, c.y)];
            [path lineToPoint:c];
            [path lineToPoint:NSMakePoint(c.x, c.y + dy)];
            [path stroke];
        }

        // "EDID" chip with pins, bottom right.
        NSRect chip = NSMakeRect(620, 150, 220, 160);
        [RGB(255, 196, 60) setFill];
        for (int i = 0; i < 4; i++) {
            CGFloat x = NSMinX(chip) + 30 + i * 46;
            [Rounded(NSMakeRect(x, NSMinY(chip) - 22, 22, NSHeight(chip) + 44), 8) fill];
        }
        [RGB(30, 34, 60) setFill];
        [Rounded(chip, 26) fill];
        [RGB(255, 196, 60) setStroke];
        NSBezierPath *chipBorder = Rounded(NSInsetRect(chip, 6, 6), 22);
        chipBorder.lineWidth = 8;
        [chipBorder stroke];

        NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
        style.alignment = NSTextAlignmentCenter;
        NSDictionary *attributes = @{
            NSFontAttributeName: [NSFont systemFontOfSize:62 weight:NSFontWeightHeavy],
            NSForegroundColorAttributeName: RGB(255, 196, 60),
            NSParagraphStyleAttributeName: style,
        };
        NSString *label = @"EDID";
        NSSize textSize = [label sizeWithAttributes:attributes];
        [label drawInRect:NSMakeRect(NSMinX(chip), NSMidY(chip) - textSize.height / 2,
                                     NSWidth(chip), textSize.height)
           withAttributes:attributes];

        [NSGraphicsContext restoreGraphicsState];
        NSData *png = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        if (![png writeToFile:@(argv[1]) atomically:YES]) {
            fprintf(stderr, "could not write %s\n", argv[1]);
            return 1;
        }
    }
    return 0;
}
