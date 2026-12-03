import { setupActions } from './actions.js';
import { JsonRpcProvider, BrowserProvider, Contract, formatUnits, parseUnits, isAddress } from 'https://cdn.jsdelivr.net/npm/ethers@6.13.5/+esm';
const BASE_RPC='https://base-sepolia-rpc.publicnode.com', CHAIN=84532n;
const REGISTRY='0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e';
let treasuryAddress='0x9ba8349dd1Ac3752dB41f6DA291d494F155c7B29';
let orgId='0xaa6d579f8a73696005257938e2da0e67b74de31df18ebaaf1eb13baec729afa3';
const REGISTRY_ABI=['function getOrganization(bytes32) view returns ((bytes32 orgId,string name,address admin,bool active,uint64 createdAt))','function orgEpoch(bytes32) view returns (uint64)'];
const TREASURY_ABI=['function getOrgAccounting(bytes32) view returns (uint256 balance,uint256 reserved,uint256 available,uint256 totalPaid,uint256 totalReleased)','function registry() view returns (address)','function usdc() view returns (address)'];
const USDC='0x036CbD53842c5426634e7929541eC2318f3dCF7e';
const $=id=>document.getElementById(id);
const provider=new JsonRpcProvider(BASE_RPC,Number(CHAIN),{staticNetwork:true});
let snapshot=null,loading=false;
async function configure(){
 const response=await fetch('/api/config',{cache:'no-store'});
 if(response.status===404){set('ai-settings-status','Local AI service is not running on this site. Treasury reads and wallet actions remain available.');return}
 if(!response.ok)throw Error('Financial service configuration unavailable');
 const config=await response.json();
 if(config.chain_id!==Number(CHAIN)||config.registry?.toLowerCase()!==REGISTRY.toLowerCase()||config.usdc?.toLowerCase()!==USDC.toLowerCase()||!isAddress(config.treasury))throw Error('Financial service configuration mismatch');
 set('ai-settings-status','Local assessment service configured for '+(config.model||'an unspecified model')+'. A genuine assessment response must still be checked.');
 treasuryAddress=config.treasury;
 $('treasury-link').href='https://sepolia.basescan.org/address/'+treasuryAddress;
 $('treasury-doc-link').href='https://sepolia.basescan.org/address/'+treasuryAddress;
}
const set=(id,value)=>{$(id).textContent=value};
function status(message,type=''){const el=$('notice');el.textContent=message;el.className='notice '+type}
function money(raw){const value=formatUnits(raw,6);const [whole,frac='']=value.split('.');return BigInt(whole).toLocaleString('en-US')+'.'+(frac+'000000').slice(0,6)+' USDC'}
function reset(){snapshot=null;for(const id of ['available','balance','reserved','paid'])set(id,'—');set('org-status','Unverified');set('org-name','—');set('org-epoch','');set('block-ref','No verified snapshot');set('evaluation','No verified chain state available.')}
async function load(){
 if(loading)return;loading=true;$('refresh').disabled=true;$('select-org').disabled=true;reset();status('Reading Base Sepolia registry and treasury. No transaction will be sent.');
 const selectedOrg=orgId;
 try{
  const chainId=BigInt(await provider.send('eth_chainId',[]));if(chainId!==CHAIN)throw Error('RPC returned the wrong chain ID');
  const block=await provider.getBlock('latest');if(!block||!block.hash)throw Error('Block identity unavailable');
  const registry=new Contract(REGISTRY,REGISTRY_ABI,provider);
  const treasury=new Contract(treasuryAddress,TREASURY_ABI,provider);
  const [registryCode,treasuryCode]=await Promise.all([provider.getCode(REGISTRY,block.number),provider.getCode(treasuryAddress,block.number)]);
  if(registryCode==='0x'||treasuryCode==='0x')throw Error('Expected contract bytecode not found');
  const [org,epoch,account,linkedRegistry,token]=await Promise.all([
    registry.getOrganization(selectedOrg,{blockTag:block.number}),
    registry.orgEpoch(selectedOrg,{blockTag:block.number}),
    treasury.getOrgAccounting(selectedOrg,{blockTag:block.number}),
    treasury.registry({blockTag:block.number}),
    treasury.usdc({blockTag:block.number})
  ]);
  if(!isAddress(linkedRegistry)||linkedRegistry.toLowerCase()!==REGISTRY.toLowerCase())throw Error('Treasury registry link does not match expected registry');
  if(token.toLowerCase()!==USDC.toLowerCase())throw Error('Treasury token address does not match expected Base Sepolia USDC');
  if(org.orgId.toLowerCase()!==selectedOrg.toLowerCase())throw Error('Organization ID mismatch');
  if(account.available!==account.balance-account.reserved)throw Error('Accounting invariant failed: available != balance - reserved');
  if(!org.active)throw Error('Organization is inactive; financial check disabled');
  const confirm=await provider.getBlock(block.number);
  if(!confirm||confirm.hash!==block.hash)throw Error('Block hash changed during snapshot verification');
  snapshot={block:block.number,hash:block.hash,available:account.available,active:org.active,orgId:selectedOrg};
  set('org-name',org.name);set('org-address',selectedOrg);
  set('org-status','Active');set('org-epoch','Epoch '+epoch.toString());
  set('available',money(account.available));set('balance',money(account.balance));
  set('reserved',money(account.reserved));set('paid',money(account.totalPaid));
  set('block-ref','Base Sepolia block '+block.number+' · '+block.hash);
  status('Verified contract reads at Base Sepolia block '+block.number+'. These are contract accounting values, not independent token-balance reconciliation.','ok');
  set('evaluation','Chain state loaded. Enter a proposed amount to check affordability.');
 }catch(e){reset();status('Unable to verify treasury state: '+(e?.shortMessage||e?.message||String(e))+'. No financial values will be displayed.','error')}
 finally{loading=false;$('refresh').disabled=false;$('select-org').disabled=false}
}
function selectOrg(){
 const candidate=$('organization-id').value.trim();
 if(!/^0x[0-9a-fA-F]{64}$/.test(candidate)||BigInt(candidate)===0n){status('Enter a nonzero 32-byte organization ID.','error');return}
 orgId=candidate;set('ai-result','AI assessment will use the selected organization.');load();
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
async function askAI(){
 const el=$('ai-result'),button=$('ai-button');
 el.className='evaluation';el.textContent='Requesting a fresh Base Sepolia snapshot and local Ollama assessment.';
 button.disabled=true;
 try{
  const selectedOrg=orgId;
  const response=await fetch('/api/assess',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({org_id:selectedOrg,amount:$('amount').value.trim()}),cache:'no-store'});
  const result=await response.json();
  if(!response.ok)throw Error(result.error||'Local assessment unavailable');
  const s=result.snapshot;
  if(s.chain_id!==84532||s.org_id.toLowerCase()!==selectedOrg.toLowerCase()||s.treasury.toLowerCase()!==treasuryAddress.toLowerCase()||selectedOrg!==orgId)throw Error('Assessment source mismatch');
  el.classList.add(s.affordable_at_snapshot&&result.ai.recommendation==='review'?'pass':'fail');
  el.textContent=`${result.ai.recommendation.toUpperCase()}: ${result.ai.reason} Verified at Base Sepolia block ${s.block} (${s.block_hash}). Model: ${result.model}. No funds were reserved and no authorization was granted.`;
  set('ai-settings-status','Local AI assessment returned '+result.ai.recommendation+' from '+result.model+' using Base Sepolia block '+s.block+'. This service is available only from the host running it.');
 }catch(e){el.classList.add('fail');el.textContent='AI assessment unavailable: '+(e?.message||String(e))+'. No AI result was substituted.'}
 finally{button.disabled=false}
}
let connectedAccount=null;
let walletProvider=null;
let walletChain=null;
const walletButton=$('connect'),walletMenu=$('wallet-menu');
function walletRender(){
 const active=Boolean(connectedAccount);
 walletButton.textContent=active?'Connected':'Connect wallet';
 walletButton.setAttribute('aria-expanded',String(active&&!walletMenu.hidden));
 $('wallet-address').textContent=active?connectedAccount:'';
 $('wallet-network').textContent=walletChain===CHAIN?'Base Sepolia · 84532':'Wallet network differs from Base Sepolia';
 $('switch-network').hidden=!active||walletChain===CHAIN;
 if(!active)walletMenu.hidden=true;
}
function walletReset(){
 connectedAccount=null;walletProvider=null;walletChain=null;walletMenu.hidden=true;walletRender();
}
async function syncWallet(){
 if(!window.ethereum||!connectedAccount)return;
 try{
  const accounts=await window.ethereum.request({method:'eth_accounts'});
  if(!accounts.some(a=>a.toLowerCase()===connectedAccount.toLowerCase())){walletReset();return}
  walletChain=BigInt(await window.ethereum.request({method:'eth_chainId'}));walletRender();
 }catch{walletReset()}
}
async function connect(){
 if(connectedAccount){walletMenu.hidden=!walletMenu.hidden;walletRender();return}
 if(!window.ethereum){status('No injected wallet found. Install a supported wallet extension to connect.','error');return}
 try{
  walletProvider=new BrowserProvider(window.ethereum);
  const accounts=await walletProvider.send('eth_requestAccounts',[]);
  if(!accounts.length)throw Error('No wallet account selected');
  connectedAccount=accounts[0];
  walletChain=BigInt(await window.ethereum.request({method:'eth_chainId'}));
  walletMenu.hidden=true;walletRender();
  if(walletChain!==CHAIN){walletMenu.hidden=false;walletRender();status('Wallet connected. Select Switch to Base Sepolia in the wallet menu before any future transaction.');}
 }catch(e){walletReset();status('Wallet connection was not completed: '+(e?.shortMessage||e?.message||String(e)),'error')}
}
async function switchNetwork(){
 if(!window.ethereum||!connectedAccount)return;
 try{
  await window.ethereum.request({method:'wallet_switchEthereumChain',params:[{chainId:'0x14a34'}]});
  await syncWallet();
 }catch(e){
  if(e?.code===4902){
   try{await window.ethereum.request({method:'wallet_addEthereumChain',params:[{chainId:'0x14a34',chainName:'Base Sepolia',nativeCurrency:{name:'Ether',symbol:'ETH',decimals:18},rpcUrls:[BASE_RPC],blockExplorerUrls:['https://sepolia.basescan.org']}]});await syncWallet()}
   catch(err){status('Network addition was not completed: '+(err?.message||String(err)),'error')}
  }else status('Network switch was not completed: '+(e?.message||String(e)),'error');
 }
}
const routeNames=new Set(['home','overview','evaluate','commitments','activity','settings','product','how','docs']);
function route(){
 const requested=location.hash.slice(1),current=routeNames.has(requested)?requested:'home';
 document.body.classList.toggle('public-mode',['home','product','how','docs'].includes(current));document.body.classList.remove('nav-open');$('mobile-menu').setAttribute('aria-expanded','false');
 for(const name of routeNames){const panel=$(name);panel.hidden=name!==current}
 document.querySelectorAll('[data-route]').forEach(link=>{
  const active=link.dataset.route===current;
  link.classList.toggle('selected',active);
  if(active)link.setAttribute('aria-current','page');else link.removeAttribute('aria-current');
 });
 document.querySelector('.breadcrumb').textContent='Workspace / '+({home:'Home',overview:'Treasury dashboard',evaluate:'Commitment workshop',commitments:'Commitment details',activity:'Reactive activities',settings:'AI & agent settings',product:'Product',how:'How it works',docs:'Docs & evidence'}[current]);
 window.scrollTo({top:0,left:0,behavior:'instant'});
}
$('refresh').addEventListener('click',load);
$('select-org').addEventListener('click',selectOrg);
$('organization-id').addEventListener('keydown',event=>{if(event.key==='Enter')selectOrg()});
$('evaluate-button').addEventListener('click',evaluate);
$('ai-button').addEventListener('click',askAI);
walletButton.addEventListener('click',connect);
$('disconnect').addEventListener('click',()=>{walletReset();status('Disconnected from Pact interface. Wallet extension permissions are managed in your wallet settings.');});
$('switch-network').addEventListener('click',switchNetwork);
document.addEventListener('click',event=>{if(connectedAccount&&!event.target.closest('.wallet-control')){walletMenu.hidden=true;walletRender()}});
if(window.ethereum){
 window.ethereum.on?.('accountsChanged',accounts=>{
  if(!connectedAccount)return;
  if(!accounts.length){walletReset();return}
  connectedAccount=accounts[0];syncWallet();
 });
 window.ethereum.on?.('chainChanged',()=>{if(connectedAccount)syncWallet()});
 window.ethereum.on?.('disconnect',walletReset);
}
window.addEventListener('hashchange',route);
$('mobile-menu').addEventListener('click',()=>{$('mobile-menu').setAttribute('aria-expanded',String(document.body.classList.toggle('nav-open')))});
$('organization-id').value=orgId;walletRender();route();configure().then(load).catch(e=>{reset();set('ai-settings-status','Configuration check failed: '+e.message);status('Unable to verify app configuration: '+e.message,'error')});

setupActions({currentOrg:()=>orgId,currentTreasury:()=>treasuryAddress,refresh:load,onCreated:id=>{$('organization-id').value=id;selectOrg();}});
