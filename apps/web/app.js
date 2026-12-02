import { JsonRpcProvider, BrowserProvider, Contract, formatUnits, parseUnits, isAddress } from 'https://cdn.jsdelivr.net/npm/ethers@6.13.5/+esm';
const BASE_RPC='https://sepolia.base.org', CHAIN=84532n;
const REGISTRY='0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e';
const TREASURY='0x416f8658554465c7E043bE0A2A477E1b4bed1adF';
const ORG='0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3';
const REGISTRY_ABI=['function getOrganization(bytes32) view returns ((bytes32 orgId,string name,address admin,bool active,uint64 createdAt))','function orgEpoch(bytes32) view returns (uint64)'];
const TREASURY_ABI=['function getOrgAccounting(bytes32) view returns (uint256 balance,uint256 reserved,uint256 available,uint256 totalPaid,uint256 totalReleased)','function registry() view returns (address)','function usdc() view returns (address)'];
const USDC='0x036CbD53842c5426634e7929541eC2318f3dCF7e';
const $=id=>document.getElementById(id);
const provider=new JsonRpcProvider(BASE_RPC,Number(CHAIN),{staticNetwork:true});
let snapshot=null,loading=false;
const set=(id,value)=>{$(id).textContent=value};
function status(message,type=''){const el=$('notice');el.textContent=message;el.className='notice '+type}
function money(raw){const value=formatUnits(raw,6);const [whole,frac='']=value.split('.');return Number(whole).toLocaleString('en-US')+'.'+(frac+'00').slice(0,2)+' USDC'}
function reset(){snapshot=null;for(const id of ['available','balance','reserved','paid'])set(id,'—');set('org-status','Unverified');set('org-name','—');set('org-epoch','');set('block-ref','No verified snapshot');set('evaluation','No verified chain state available.')}
async function load(){
 if(loading)return;loading=true;$('refresh').disabled=true;reset();status('Reading Base Sepolia registry and treasury. No transaction will be sent.');
 try{
  const network=await provider.getNetwork();if(network.chainId!==CHAIN)throw Error('RPC returned the wrong chain ID');
  const block=await provider.getBlock('latest');if(!block||!block.hash)throw Error('Block identity unavailable');
  const registry=new Contract(REGISTRY,REGISTRY_ABI,provider);
  const treasury=new Contract(TREASURY,TREASURY_ABI,provider);
  const [registryCode,treasuryCode]=await Promise.all([provider.getCode(REGISTRY,block.number),provider.getCode(TREASURY,block.number)]);
  if(registryCode==='0x'||treasuryCode==='0x')throw Error('Expected contract bytecode not found');
  const [org,epoch,account,linkedRegistry,token]=await Promise.all([
    registry.getOrganization(ORG,{blockTag:block.number}),
    registry.orgEpoch(ORG,{blockTag:block.number}),
    treasury.getOrgAccounting(ORG,{blockTag:block.number}),
    treasury.registry({blockTag:block.number}),
    treasury.usdc({blockTag:block.number})
  ]);
  if(!isAddress(linkedRegistry)||linkedRegistry.toLowerCase()!==REGISTRY.toLowerCase())throw Error('Treasury registry link does not match expected registry');
  if(token.toLowerCase()!==USDC.toLowerCase())throw Error('Treasury token address does not match expected Base Sepolia USDC');
  if(org.orgId.toLowerCase()!==ORG.toLowerCase())throw Error('Organization ID mismatch');
  if(account.available!==account.balance-account.reserved)throw Error('Accounting invariant failed: available != balance - reserved');
  if(!org.active)throw Error('Organization is inactive; financial check disabled');
  const confirm=await provider.getBlock(block.number);
  if(!confirm||confirm.hash!==block.hash)throw Error('Block hash changed during snapshot verification');
  snapshot={block:block.number,hash:block.hash,available:account.available,active:org.active};
  set('org-name',org.name);set('org-address',ORG);
  set('org-status','Active');set('org-epoch','Epoch '+epoch.toString());
  set('available',money(account.available));set('balance',money(account.balance));
  set('reserved',money(account.reserved));set('paid',money(account.totalPaid));
  set('block-ref','Base Sepolia block '+block.number+' · '+block.hash);
  status('Verified contract reads at Base Sepolia block '+block.number+'. These are contract accounting values, not independent token-balance reconciliation.','ok');
  set('evaluation','Chain state loaded. Enter a proposed amount to check affordability.');
 }catch(e){reset();status('Unable to verify treasury state: '+(e?.shortMessage||e?.message||String(e))+'. No financial values will be displayed.','error')}
 finally{loading=false;$('refresh').disabled=false}
}
function evaluate(){
 const el=$('evaluation');el.className='evaluation';
 if(!snapshot){el.textContent='Cannot assess: a verified on-chain snapshot is required.';return}
 const value=$('amount').value.trim();
 if(!/^(?:0|[1-9]\d*)(?:\.\d{1,6})?$/.test(value)){el.textContent='Enter a positive USDC amount with at most 6 decimal places.';return}
 try{
 const amount=parseUnits(value,6);if(amount<=0n)throw Error('Amount must be greater than zero');
 const ok=amount<=snapshot.available;
 el.classList.add(ok?'pass':'fail');
 el.textContent=ok?'Within currently available accounting funds at block '+snapshot.block+'. This does not reserve funds or grant governance approval.':'Exceeds available accounting funds at block '+snapshot.block+'. Pact should not promise this amount without additional available funds.';
 }catch(e){el.textContent=e.message}
}
async function connect(){
 if(!window.ethereum){set('wallet-state','No injected wallet detected');return}
 try{
 const wallet=new BrowserProvider(window.ethereum);const accounts=await wallet.send('eth_requestAccounts',[]);
 const network=await wallet.getNetwork();set('wallet-state',(accounts[0]||'').slice(0,6)+'…'+(accounts[0]||'').slice(-4)+(network.chainId===CHAIN?' · Base Sepolia':' · Wrong network'));
 }catch(e){set('wallet-state','Wallet connection declined or unavailable')}
}
$('refresh').addEventListener('click',load);$('evaluate-button').addEventListener('click',evaluate);$('connect').addEventListener('click',connect);
load();
