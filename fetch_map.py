import json,math,urllib.request
def ll(a):return math.radians(a)
def dist(a,b):return 6371*math.hypot(ll(b[0]-a[0])*math.cos(ll(a[1])),ll(b[1]-a[1]))
u="https://router.project-osrm.org/route/v1/driving/39.2803,-6.8160;37.6612,-6.8242?overview=full&geometries=geojson"
c=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":"TanzanTruck/0.6"}),timeout=60))["routes"][0]["geometry"]["coordinates"]
cum=[0]
for a,b in zip(c,c[1:]):cum.append(cum[-1]+dist(a,b))
km=cum[-1];assert 150<km<260,km
pts=[];j=0
for n in range(int(km*2)+1):
    d=n/2
    while cum[j+1]<d:j+=1
    f=(d-cum[j])/max(cum[j+1]-cum[j],1e-9)
    lon,lat=[c[j][k]+(c[j+1][k]-c[j][k])*f for k in (0,1)]
    pts.append([round((lon-c[0][0])*111320*math.cos(ll(c[0][1]))/40,1),round(-(lat-c[0][1])*110540/40,1)])
def at(p):return round(cum[min(range(len(c)),key=lambda i:dist(c[i],p))],1)
towns=[]
for name,p,r in [("Dar es Salaam",(39.2803,-6.816),14),("Kimara",(39.17,-6.785),3),("Kibaha",(38.92,-6.77),5),("Mlandizi",(38.74,-6.71),3),("Chalinze",(38.35,-6.64),4),("Morogoro",(37.66,-6.824),9)]:
    k=at(p);towns.append([name,max(0,k-r),min(km,k+r)])
v=at((38.61,-6.68))
json.dump({"km":round(km,1),"pts":pts,"towns":towns,"scale_km":v,"police":[at((39.05,-6.775)),at((38.15,-6.67))],"fuel":[at((38.35,-6.64)),at((37.95,-6.75))],"rest":[at((38.2,-6.66))]},open("route.json","w"))
print("barabara km",km,"mizani km",v)
