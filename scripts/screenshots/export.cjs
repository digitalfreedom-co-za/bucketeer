const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const { chromium } = require('playwright-core');

const [source, dest, ...locales] = process.argv.slice(2);
if (!source || !dest) throw Error('Usage: node export.cjs <captures> <out> [locale ...]');
const [fields, ...rows] = fs.readFileSync(path.join(__dirname,'captions.tsv'),'utf8').trim().split('\n').map(line=>line.split('\t'));
const sequence = ['browser','sync','accounts','dashboard','versions','metadata','activity','encryption','menu','pro'];
const slots = fields.slice(1);
const url = (...parts) => pathToFileURL(path.resolve(...parts)).href;
const icon = url(__dirname,'../../Bucketeer/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png');

async function run(){
  const browser = await chromium.launch({channel:'chrome',headless:true});
  try {
    const page = await browser.newPage({viewport:{width:1440,height:900},deviceScaleFactor:2});
    await page.goto(url(__dirname,'layout.html'));
    for (const [locale,...copy] of rows){
      if(locales.length && !locales.includes(locale)) continue;
      if(copy.length!==slots.length || copy.some(x=>!x)) throw Error('Incomplete captions for '+locale);
      for(const website of [false,true]){
        const dir=path.join(dest,website?'Web':'APP_DESKTOP',locale);
        fs.mkdirSync(dir,{recursive:true});
        const names=website?slots.filter(n=>n!=='menu'):sequence;
        const sizes=[];
        for (const [index,name] of names.entries()){
          const args={name,locale,website,index,count:names.length,caption:copy[slots.indexOf(name)],source:url(source,locale)+'/',icon};
          const size=await page.evaluate(opts=>window.render(opts),args);
          sizes.push(parseFloat(size));
          const label=website && name==='accounts'?'add_account':name;
          const file=String(index+1).padStart(2,'0')+'_'+label+'.png';
          await page.screenshot({path:path.join(dir,file),type:'png',animations:'disabled'});
        }
        console.log(locale,website?'Web':'Store',names.length,Math.min(...sizes));
      }
    }
  } finally {await browser.close()}
}
run().catch(error=>{console.error(error);process.exitCode=1});
