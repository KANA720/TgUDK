class TgMutator extends Mutator
    hidecategories(Navigation,Movement,Collision);

function InitMutator(string Options, out string ErrorMessage)
{
    LogInternal("tamere" @ Options);
    //return;    
}

defaultproperties
{
    // Reference: SpriteComponent'TgMod_New.Default__TgMutator.Sprite'
    // TemplateOwnerClass: none
    // TemplateOwnerName: 'Sprite'
    // Archetype: SpriteComponent'Engine.Default__Mutator.Sprite'
    begin object name="Sprite"
        ReplacementPrimitive=none
    end object
    Components[0]=Sprite
}