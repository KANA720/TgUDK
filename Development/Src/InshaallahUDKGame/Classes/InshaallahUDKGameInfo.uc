/**
 * Copyright 1998-2014 Epic Games, Inc. All Rights Reserved.
 */
class InshaallahUDKGameInfo extends GameInfo;

auto State PendingMatch
{
Begin:
	StartMatch();
}

defaultproperties
{
	HUDType=class'GameFramework.MobileHUD'
	PlayerControllerClass=class'InshaallahUDKGame.InshaallahUDKPlayerController'
	DefaultPawnClass=class'InshaallahUDKGame.InshaallahUDKPawn'
	bDelayedStart=false
}


