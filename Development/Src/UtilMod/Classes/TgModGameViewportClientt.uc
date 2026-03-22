class TgModGameViewportClientt extends TgGameViewportClient within Engine
    transient
    config(Engine);
	
var bool shouldDrawUI;

var int clipY;
var int drawY;
var int scrollOffset;

var int CurrentCategory;
var int CurrentModule;
var int currentSetting;
var int currentValue;

var bool isCategoryExpanded;
var bool isModuleExpanded;
var bool isSettingExpanded;

var array<string> SiegeMapIDs;
var array<string> SiegeMapNames;

var int count;

var ModuleManager moduleManager;
var DrawingUtil drawingUtil;
var Category Categories;

var array<Module> curCategoryModules;

function PostRender( Canvas Canvas )
{
	local int i;
	local bool isSelected;
	
    super.PostRender(Canvas);
	
	clipY = 120;

	drawingUtil.drawText(Canvas, "CINNAMON'S UTIL MENU FOR PALADINS, PRESS F4 TO" @ (shouldDrawUI ? "HIDE" : "SHOW"), 30, 85, 255, 255, 255, true, false, false); // Draw main text

	if(!shouldDrawUI) return;

	drawingUtil.drawRect(Canvas, 30, 110, 170, 20 + (20 * Categories.CategoriesLength()), 0, 0, 0, 200);

	for(i = 0; i < Categories.CategoriesLength(); i++) {
		drawingUtil.drawText(Canvas, Categories.GetCategoryDisplayName(Categories.GetAllCategories()[i]), 60, 120 + (i * 20), 255, 255, 255, true, i == CurrentCategory, true);
		if(i == CurrentCategory) {
			drawingUtil.drawText(Canvas, ">>", 35, 120 + (i * 20), 255, 100, 255, false, false, false); // Highlight the selected category
		}
	}
	if(isCategoryExpanded) {
		curCategoryModules = moduleManager.getModulesByCategory(Categories.GetAllCategories()[CurrentCategory]);
		//`log(curCategoryModules.Length);
		
		drawingUtil.drawRect(Canvas, 205, 110, 170, 20 + (20 * Categories.CategoriesLength()), 0, 0, 0, 200);

		for(i = 0; i < curCategoryModules.Length; i++) {
			drawingUtil.drawText(Canvas, curCategoryModules[i].getModuleDisplayName() , 235, 120 + (i * 20), 255, 255, 255, true, curCategoryModules[i].isEnabled(), curCategoryModules[i].isTogglable()); // Draw module names
			if(i == CurrentModule) {
				drawingUtil.drawText(Canvas, ">>", 210, 120 + (i * 20), 255, 100, 255, false, false, false); // Highlight the selected module
			}
		}


		if(isModuleExpanded) {
			drawingUtil.drawRect(Canvas, 380, 110, 170, 20 + (20 * Categories.CategoriesLength()), 0, 0, 0, 200);

			for(i = 0; i < curCategoryModules[CurrentModule].getSettings().Length; i++) {
				drawingUtil.drawText(Canvas, curCategoryModules[CurrentModule].getSettings()[i].getDisplayName(), 410, 120 + (i * 20), 255, 255, 255, true, false, false);
				if(i == CurrentSetting) {
					drawingUtil.drawText(Canvas, ">>", 385, 120 + (i * 20), 255, 100, 255, false, false, false); // Highlight the selected module
				}
			}
		}


		if(isSettingExpanded) {
			drawingUtil.drawRect(Canvas, 555, 110, 170, 20 + (20 * Categories.CategoriesLength()), 0, 0, 0, 200);

			switch(curCategoryModules[CurrentModule].getSettings()[currentSetting].getType()) {
				case SingleSelect:
					`log("current value :" @ scrollOffset);
					for(i = 0; i < SingleSelectSetting(curCategoryModules[CurrentModule].getSettings()[currentSetting]).getOptions().Length; i++) {
						drawY = clipY + (i * 20) - scrollOffset;
						if(drawY >= clipY && drawY <= clipY - 20 + (20 * Categories.CategoriesLength())) {
							drawingUtil.drawText(Canvas, SingleSelectSetting(curCategoryModules[CurrentModule].getSettings()[currentSetting]).getOption(i), 585, drawY, 255, 255, 255, true, SingleSelectSetting(curCategoryModules[CurrentModule].getSettings()[currentSetting]).isSelectedOption(SingleSelectSetting(curCategoryModules[CurrentModule].getSettings()[currentSetting]).getOptions()[i]), true);
						}
						if(i == currentValue) {
							drawingUtil.drawText(Canvas, ">>", 560, drawY, 255, 100, 255, false, false, false); // Highlight the selected module
						}
					}
				break;
			}
		}
	}
}

function test()
{
	`log("Test xx function called");
}

exec function unrollMenu()
{
  shouldDrawUI =! shouldDrawUI;
}

event bool Init(out string OutError)
{
    // Create the viewport's console.
	ViewportConsole = new(Self) class'Engine.Console';

	drawingUtil = new class'DrawingUtil';
	drawingUtil.initDU();

	ModuleManager = new class'ModuleManager';
	ModuleManager.registerModules();

	Categories = new class'Category';
	Categories.InitCategories();

	if ( InsertInteraction(ViewportConsole) == -1 )
	{
		OutError = "Failed to add interaction to GlobalInteractions array:" @ ViewportConsole;
		return false;
	}

    SetConsoleTarget(0);
	count = 0;
    return super.Init(OutError);
}

/**
 * Sets the player which console commands will be executed in the context of.
 */
exec function SetConsoleTarget(int PlayerIndex)
{
	if (ViewportConsole != none)
	{
		if(PlayerIndex >= 0 && PlayerIndex < GamePlayers.Length)
		{
			ViewportConsole.ConsoleTargetPlayer = GamePlayers[PlayerIndex];
		}
		else
		{
			ViewportConsole.ConsoleTargetPlayer = None;
		}
	}
}

exec function selectCategory() {
	local Module m;
	if(isSettingExpanded) {
		switch(curCategoryModules[CurrentModule].getSettings()[currentSetting].getType()) {
			case SingleSelect:
				SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).setSelectedOption(currentValue);
				`log(SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getSelectedOption());
			break;
		}
		return;
	}
	m = curCategoryModules[CurrentModule];
	
    m.onToggle(TgPlayerController(self.GetPlayerOwner(0).Actor));
}

exec function nextCategory()
{
	if(!isCategoryExpanded) {
		CurrentCategory++;
		if (CurrentCategory >= Categories.CategoriesLength())
			CurrentCategory = 0;
		return;
	}
	if(!isModuleExpanded) {
		CurrentModule++;
		if (CurrentModule >= curCategoryModules.Length)
			CurrentModule = 0;
		return;
	}
	if(!isSettingExpanded) {
		CurrentSetting++;
		if(currentSetting >= curCategoryModules[currentModule].getSettings().Length)
			currentSetting = 0;
		return;
	}
	switch(curCategoryModules[CurrentModule].getSettings()[currentSetting].getType()) {
		case SingleSelect:
			if(currentValue >= 5) {
				ScrollOffset += 20;
			}
			currentValue++;
			if(currentValue >= SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getOptions().Length) {
				currentValue = 0;
				scrollOffset = 0;
			}
		break;
	}
}

exec function prevCategory()
{
	if(!isCategoryExpanded) {
		CurrentCategory--;
		if (CurrentCategory < 0)
			CurrentCategory = Categories.CategoriesLength() - 1;
		return;
	}
	if(!isModuleExpanded) {
		CurrentModule--;
		if (CurrentModule < 0)
			CurrentModule = curCategoryModules.Length - 1;
		return;
	}
	if(!isSettingExpanded) {
		CurrentSetting--;
		if(currentSetting < 0)
			currentSetting = curCategoryModules[currentModule].getSettings().Length - 1;
		return;
	}
	switch(curCategoryModules[CurrentModule].getSettings()[currentSetting].getType()) {
		case SingleSelect:
			scrollOffset = Max(0, scrollOffset - 20);
			currentValue--;
			if(currentValue < 0) {
				currentValue = SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getOptions().Length - 1;
				scrollOffset = 20 * SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getOptions().Length - 200;
			}
			if(currentValue > 20 * SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getOptions().Length - 200) {
				currentValue = SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getOptions().Length - 1;
				scrollOffset = 20 * SingleSelectSetting(curCategoryModules[currentModule].getSettings()[currentSetting]).getOptions().Length - 200;
			}
		break;
}
}

exec function expandCategory()
{
	if(!isCategoryExpanded) {
		isCategoryExpanded = true;
		return;
	}
	if(!isModuleExpanded) {
		if(curCategoryModules[currentModule].hasSettings())
			isModuleExpanded = true;
		return;
	}
	if(!isSettingExpanded) {
		switch(curCategoryModules[CurrentModule].getSettings()[currentSetting].getType()) {
		case SingleSelect:
			isSettingExpanded = true;
		break;
	}
	}
}

exec function unexpandCategory()
{
	if(isSettingExpanded) {
		isSettingExpanded = false;
		return;
	}
	if(isModuleExpanded) {
		currentValue = 0;
		isModuleExpanded = false;
		return;
	}
	if(isCategoryExpanded) {
		CurrentModule = 0;
		isCategoryExpanded = false;
	}
}

delegate bool HandleInputChar( int ControllerId, string Unicode ) {
	return super.HandleInputChar(ControllerId, Unicode);
}

