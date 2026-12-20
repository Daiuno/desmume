#if defined(__APPLE__) && __has_include("../../../../../ManicEmu/Pokewalker/WalkerCart.hpp")
#include "../../../../../ManicEmu/Pokewalker/WalkerCart.hpp"
#endif
/*
	Copyright (C) 2013-2017 DeSmuME team

	This file is free software: you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation, either version 2 of the License, or
	(at your option) any later version.

	This file is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License
	along with the this software.  If not, see <http://www.gnu.org/licenses/>.
*/

//this file contains the components used for emulating standard gamecard "MC" devices (eeprom, fram, flash)
//this is largely done by accessing the BackupDevice resources in the core emulator

#include "slot1comp_mc.h"

#include "../MMU.h"
#include "../NDSSystem.h"

Slot1Comp_MC g_Slot1Comp_MC;

u8 Slot1Comp_MC::auxspi_transaction(int PROCNUM, u8 value)
{
#ifdef MANIC_WALKER_CART
    if (manicCart.enabled) {
        unsigned pos = manicCart.position++;
        bool last = !(MMU.AUX_SPI_CNT & 0x40);
        u8 result = 0;
        if (!pos) manicCart.command = value;
        else if (!manicCart.command) {
            if (last) MMU_new.backupDevice.reset_command();
            result = MMU_new.backupDevice.data_command(value, PROCNUM);
        } else if (manicCart.command == 8) result = 0xaa;
        else result = manicCart.transfer(manicCart.command, value, pos);
        if (last) manicCart.finish(manicCart.command, pos);
        return result;
    }
#endif

	return MMU_new.backupDevice.data_command(value, PROCNUM);
}

void Slot1Comp_MC::auxspi_reset(int PROCNUM)
{
#ifdef MANIC_WALKER_CART
    if (manicCart.enabled) return;
#endif

	MMU_new.backupDevice.reset_command();
}

void Slot1Comp_MC::connect()
{
#ifdef MANIC_WALKER_CART
    manicCart.select(T1ReadLong((u8*)gameInfo.header.gameCode, 0));
#endif

	//gamehack: not really a game hack
	if(gameInfo.IsCode("AXBJ"))
		MMU_new.backupDevice.uninitializedValue = 0x00; // Daigassou! Band Brothers DX (JP)
}