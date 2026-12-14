"""Select final GLBs from the Blender staging area. No archive is included in git.
Optional resources for Bernardo's local playtest are scoped to assets/local_psx.
"""
from pathlib import Path
import json,shutil
from select_assets import ROOT,cache
book=json.loads((cache/'preview.json').read_text())
public="""car2 car3 car4 car5 guard_rail manhole_cover book_blue_04 book_red_01 book_brown_02
box_01 box_02 box_03 box_04 rolling_tool_chest wood_pallet papers_envolope_redacted papers_log_1_stack
bush_01 bush_02 bush_03 bush_04 bush_05 sapling rock_handpainted_1 rock_handpainted_2 rock_handpainted_3 rock_handpainted_4 rock_handpainted_5
drink_can_soda_2 drink_can_soda_4 food_baking_flour panel_electrical_closed panel_misc""".split()
private="""busstop_clean_bench traffic_cone_square_rubber metaltrashcan_closed trashbag_1 pipe pipe_corner vent_cover
beer_bottle bowl_01 bowl_04 clean_plate dirty_plate fork microwave pan pizza_box_semi_close_with_pizza pizza_slice soda_bottle spoon toasted_toast toaster
loft_orange loft_papaya loft_pineapple loft_banana loft_mango loft_watermelon loft_onion loft_apple loft_rice loft_sauce loft_broom loft_basket loft_soap_powder loft_plants loft_magazine loft_control
farm_phone farm_books farm_armchair farm_desk_lamp farm_box_strawberries farm_ceiling_fan farm_ceiling_fan_blades
trip_backpack trip_water trip_cup trip_antiseptic
home_tree_001 home_plants_flowers_010 home_toolbox home_hose home_paint_pot home_washing_machine home_mower
more_ar2 more_ar3 more_ar6 more_ar8 more_ar9 more_ar16 more_ar18 more_ar19 more_ar21
dori_guitar dori_bag dori_clothbag dori_blender_xd
sov_radio sov_kittle sov_tv sov_cup sov_jar_of_tomato sov_jar_of_pickles
bucket clock cuttingboard metallockerstorage bottles conditioner floppy
npc_f08 npc_f31 npc_f37 npc_f39 npc_f48 npc_f49 npc_m07 npc_m40 npc_m29 npc_m36 npc_m48 npc_m08 npc_m46 npc_m45""".split()
def install(name,local):
    if not local:assert book[name] in ['classic','auto']
    folder=ROOT/'assets'/('local_psx' if local else 'curated')
    folder.mkdir(exist_ok=True,parents=True)
    src=cache/'models'/(name+'.glb')
    target=folder/src.name
    if target.exists() and src.read_bytes()==target.read_bytes():return
    preset=target.with_suffix('.glb.import')
    if not preset.exists():
        preset.write_text('[remap]\nimporter="scene"\n\n[params]\nmeshes/generate_lods=false\nanimation/import=false\ngltf/embedded_image_handling=3\n',encoding='utf8')
    shutil.copyfile(src,target)
if __name__=='__main__':
    for name in public:install(name,False)
    for name in private:install(name,True)
    for stem in ['Car_Door_Close','Car_Engine_Start_Up','Car_Acceleration']:
        f=next((cache/'auto').rglob(stem+'.ogg'))
        shutil.copyfile(f,ROOT/'assets/som'/(stem.lower()+'.ogg'))
    print(len(public),'public GLBs,',len(private),'local GLBs, 3 audio files')
