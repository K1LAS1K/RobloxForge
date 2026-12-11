local T=require("./TowerTarget")
local p={x=0,z=0}
local rows={{id=5,x=2,z=0,progress=10,health=3},{id=2,x=4,z=0,progress=10,health=9},{id=8,x=1,z=0,progress=2,health=1},{id=1,x=0,z=0,progress=99,health=0},{id=3,x=100,z=0,progress=100,health=100}}
assert(T.select(p,4,"first",rows)==2)
assert(T.select(p,4,"last",rows)==8)
assert(T.select(p,4,"nearest",rows)==8)
assert(T.select(p,4,"strongest",rows)==2)
assert(select(2,T.select(p,0,"first",rows))=="none")
assert(select(2,T.select(p,4,"bad",rows))=="input")
table.insert(rows,rows[1])
assert(select(2,T.select(p,4,"first",rows))=="input")
print("TowerTarget OK")
