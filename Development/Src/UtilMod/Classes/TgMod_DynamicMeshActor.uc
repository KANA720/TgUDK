class TgMod_DynamicMeshActor extends Actor;

var StaticMeshComponent MeshComponent;

defaultproperties
{
    Begin Object Class=StaticMeshComponent Name=MeshComponent
        StaticMesh=StaticMesh'EngineMeshes.Cube'
    End Object

    Components.Add(MeshComponent)
    MeshComponent=MeshComponent
}