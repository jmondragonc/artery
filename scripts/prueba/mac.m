// Ventana, ratón y teclado para `paquete.py` en macOS.
//   mac ventana <pid>             escribe x y ancho alto
//   mac clic <x> <y> <veces>
//   mac tecla <código> <cmd: 0|1>
//   mac frente <pid>
#import <AppKit/AppKit.h>

static void clic(CGPoint p, int veces) {
    CGEventRef m = CGEventCreateMouseEvent(NULL, kCGEventMouseMoved, p, kCGMouseButtonLeft);
    CGEventPost(kCGHIDEventTap, m);
    CFRelease(m);
    usleep(150000);
    for (int i = 1; i <= veces; i++) {
        for (int baja = 1; baja >= 0; baja--) {
            CGEventRef e = CGEventCreateMouseEvent(NULL, baja ? kCGEventLeftMouseDown : kCGEventLeftMouseUp, p, kCGMouseButtonLeft);
            CGEventSetIntegerValueField(e, kCGMouseEventClickState, i);
            CGEventPost(kCGHIDEventTap, e);
            CFRelease(e);
            usleep(40000);
        }
    }
}

int main(int argc, char **argv) {
    @autoreleasepool {
        NSString *que = argc > 1 ? @(argv[1]) : @"";
        if ([que isEqual:@"ventana"] && argc == 3) {
            NSArray *todas = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID));
            for (NSDictionary *v in todas) {
                CGRect r;
                if ([v[(id)kCGWindowOwnerPID] intValue] != atoi(argv[2]) || [v[(id)kCGWindowLayer] intValue] != 0) continue;
                if (!CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)v[(id)kCGWindowBounds], &r) || r.size.width < 400) continue;
                printf("%.0f %.0f %.0f %.0f\n", r.origin.x, r.origin.y, r.size.width, r.size.height);
                return 0;
            }
            return 1;
        }
        if ([que isEqual:@"clic"] && argc == 5) { clic(CGPointMake(atof(argv[2]), atof(argv[3])), atoi(argv[4])); return 0; }
        if ([que isEqual:@"tecla"] && argc == 4) {
            for (int baja = 1; baja >= 0; baja--) {
                CGEventRef e = CGEventCreateKeyboardEvent(NULL, (CGKeyCode)atoi(argv[2]), baja);
                CGEventSetFlags(e, atoi(argv[3]) ? kCGEventFlagMaskCommand : 0);
                CGEventPost(kCGHIDEventTap, e);
                CFRelease(e);
                usleep(60000);
            }
            return 0;
        }
        if ([que isEqual:@"frente"] && argc == 3) {
            return [[NSRunningApplication runningApplicationWithProcessIdentifier:atoi(argv[2])] activateWithOptions:NSApplicationActivateAllWindows] ? 0 : 1;
        }
        return 2;
    }
}
