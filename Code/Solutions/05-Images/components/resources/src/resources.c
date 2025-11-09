#include "resources.h"

extern const unsigned char swift_logo_white_start[] asm("_binary_Swift_logo_white_tiff_start");
extern const unsigned char swift_logo_white_end[] asm("_binary_Swift_logo_white_tiff_end");

extern const unsigned char pragma_logo_start[] asm("_binary_Pragma_logo_tiff_start");
extern const unsigned char pragma_logo_end[] asm("_binary_Pragma_logo_tiff_end");

uint8_t *swiftLogoPtr(void) {
    return (uint8_t *)swift_logo_white_start;
}

size_t swiftLogoSize(void) {
    return swift_logo_white_end - swift_logo_white_start;
}

uint8_t *pragmaLogoPtr(void) {
    return (uint8_t *)pragma_logo_start;
}

size_t pragmaLogoSize(void) {
    return pragma_logo_end - pragma_logo_start;
}
