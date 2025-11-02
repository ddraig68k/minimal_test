#include <string.h>

#include "duart.h"

typedef struct
{
    uint8_t         imr;            // Interrupt mask register value                                    */
} mc68681_state_t;

mc68681_state_t g_duart_state;

// initialise the  DUART
void mc68681_init()
{
    g_duart_state.imr = 0;

    DUART_CRA = 0x20;       // reset receiver
    DUART_CRA = 0x10;       // reset MR pointer to MRx1

    //DUART_ACR = 0x70;       // select BAUD rate set 1, Timer clock x16

    DUART_CSRA = 0xCC;      // set TX & RX to 38400 BAUD
    DUART_MR1A = 0x93;      // set 8bits,no parity,character mode, RxRDY IRQ,RxRTS enabled
    DUART_MR2A = 0x27;      // $27 Normal Mode,enable TxRTS & TxCTS, one Stop bit
    DUART_CRA = 0x05;       // enable Receiver & Transmitter

    DUART_CRB = 0x20;       // reset receiver
    DUART_CRB = 0x10;       // reset MR pointer to MRx1

    DUART_CSRB = 0xCC;      // set TX & RX to 38400 BAUD
    DUART_MR1B = 0x93;      // set 8bits,no parity,character mode,RxRDY IRQ,RxRTS enabled
    DUART_MR2B = 0x27;      // $27 Normal Mode,enable TxRTS & TxCTS,one Stop bit
    DUART_CRB = 0x05;       // enable Receiver & Transmitter

    DUART_OPRSET = 0x05;    // $01 assert rts

    DUART_IPCR = 0x00;      // Disable pin change interrupt settings

    DUART_IMR = g_duart_state.imr;
}

uint8_t serial_has_char(void)
{
    return DUART_SRA & 0x01;
}

uint16_t serial_get(void)
{
    while ((DUART_SRA & 0x01) == 0)
    {}
    return DUART_RBA;
}

void serial_put(char c)
{
    if (c == '\n')
    {
        while ((DUART_SRA & 0x04) == 0)
        {}
        DUART_TBA = '\r';
    }
    while ((DUART_SRA & 0x04) == 0)
    {}
     DUART_TBA = c;
}
