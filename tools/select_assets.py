"""Extract only selected entries into an ignored scratch directory. Python 3.11+.
Run tools/catalog.py first. No project assets are overwritten at this stage.
"""
from pathlib import Path
import subprocess,zipfile,json,re
ROOT=Path(__file__).resolve().parents[1]
cache=ROOT/'builds/catalog'
library=ROOT/'PSX Assets Packs'
index=json.loads((cache/'index.json').read_text(encoding='utf-8'))
packs={
 'classic':'- Classic 64 Asset Pack 0.6.zip',
 'auto':'PSX_Style_Cars_by_GGBot_(August2023).zip',
 'kitchen':'PSX Kitchen Props Pack.zip',
 'urban':'URBAN.zip','street':'Street Furniture.zip','retro':'RetroModelPack.rar',
 'people':'Characters_psx_1.2.zip','loft':'All.rar','farm':'Objects_Interior(Village)_Demo.rar',
 'more':'Models pack psx - new.rar','trip':'Survival.rar','home':'House.rar'}
classic='''bush_01 bush_02 bush_03 bush_04 bush_05 sapling rock_handpainted_1 rock_handpainted_2 rock_handpainted_3 rock_handpainted_4 rock_handpainted_5 guard_rail box_01 box_02 box_03 box_04 book_brown_02 book_blue_04 book_red_01 papers_envolope_redacted papers_log_1_stack panel_misc panel_electrical_closed metal_rack_stackable Wood_Pallet food_baking_flour drink_can_soda_2 drink_can_soda_4 electrical_junctionbox_small manhole_cover'''.split()+['rolling tool chest']
kitchen='''beer_bottle bowl_01 bowl_04 clean_plate dirty_plate empty_glass fork glass_of_beer glass_of_water microwave pan pizza_box_semi_close_with_pizza pizza_full pizza_one_slice_gone pizza_slice soda_bottle spoon toast toasted_toast toaster'''.split()
urban='''street_light_clean retro_bollard_detailed Traffic_cone_square_rubber busstop_clean_bench busstop_bench busstop_alt_clean_bench dumpster_diagonal_closed_blue metaltrashcan_closed trashbag_1 pipe_corner pipe vent_cover duct_corner_sharp'''.split()
street='Conditioner GarbageBag Bottles TrashCan Floppy Box'.split()
retro='Bucket Clock CuttingBoard MetalLockerStorage EntranceMat Burner Tv'.split()
def selected(group,n):
    p=Path(n)
    ext=p.suffix.lower()
    name=p.stem
    if group in ('classic','more','loft','farm','trip','home') and ext in ['.png','.jpg']:
        return True
    if group=='classic': return ext=='.blend' and name in classic
    if group=='auto': return ext in ['.obj','.mtl','.png'] and not re.search('taxi|police|shadow|snow',n,re.I) or name in ['Car_Door_Close','Car_Engine_Start_Up','Car_Acceleration']
    if group in ('kitchen','urban'): return ext=='.glb' and name in globals()[group]
    if group in ('street','retro'): return ext in ('.png','.fbx') and name in globals()[group]
    if group=='people':
        return (('/Rig/' in n and ext=='.fbx') or ext=='.png') and re.match(r'^Character_(?:\d\d|Female_\d\d|\d\d_Female|Male_\d\d)$',name)
    return ext=='.fbx' and 'Collider' not in name
def extract():
    for group,filename in packs.items():
        source=library/filename
        if not source.is_file():continue
        folder=cache/group
        paths=[n for n in index[filename] if selected(group,n)]
        for n in paths:
            if not (folder/n).resolve().is_relative_to(folder.resolve()) or ':' in n or '..' in n:
                raise ValueError(n)
        todo=[n for n in paths if not (folder/n).exists()]
        if not todo:continue
        folder.mkdir(parents=True,exist_ok=True)
        print(group, len(todo),flush=True)
        if source.suffix=='.zip':
            with zipfile.ZipFile(source) as z:
                for n in todo:
                    target=folder/n
                    target.parent.mkdir(exist_ok=True,parents=True)
                    target.write_bytes(z.read(n))
        else:
            # One read-only tar stream per named file. Do not unpack symlinks.
            for n in todo:
                target=folder/n
                target.parent.mkdir(exist_ok=True,parents=True)
                data=subprocess.run(['tar','-xOf',str(source),n],capture_output=True,check=True).stdout
                if not data:raise ValueError(n)
                target.write_bytes(data)
if __name__=='__main__': extract()
