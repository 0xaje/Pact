import { BrowserProvider, Contract, isAddress, parseUnits } from 'https://cdn.jsdelivr.net/npm/ethers@6.13.5/+esm';

const CHAIN = 84532n;
const REGISTRY = '0xe487F30345B3Ebe9f77a07d0f012Ad4f50E5Cb3e';
const ORIGIN = '0x0A15E453E588e3948b1435f83CED8F1D80223F50';
const USDC = '0x036CbD53842c5426634e7929541eC2318f3dCF7e';
const registryAbi = [
 'function createOrganization(string,address) returns (bytes32)',
 'event OrganizationCreated(bytes32 indexed orgId,address indexed admin,string name,uint256 nonce)',
 'function getOrganization(bytes32) view returns ((bytes32 orgId,string name,address admin,bool active,uint64 createdAt))',
 'function orgEpoch(bytes32) view returns (uint64)',
 'function checkRole(bytes32,address,uint8) view returns (bool)',
 'function isAuthorizedOrigin(bytes32,uint256,address) view returns (bool)',
 'function getOriginConfig(bytes32,uint256) view returns ((address emitter,bool active))',
 'function configureOrigin(bytes32,uint256,address,bool)',
 'function grantRole(bytes32,address,uint8)'
];
const treasuryAbi = [
 'function registry() view returns (address)',
 'function usdc() view returns (address)',
 'function getOrgAccounting(bytes32) view returns (uint256 balance,uint256 reserved,uint256 available,uint256 totalPaid,uint256 totalReleased)',
 'function getCommitment(bytes32,bytes32) view returns (address recipient,uint256 originalAmount,uint256 paidAmount,uint256 outstandingAmount,uint256 releasedAmount,uint8 status,bool wasFunded)',
 'function computeCommitmentId(uint256,address,bytes32,bytes32) pure returns (bytes32)',
 'function deposit(bytes32,uint256)'
];
const tokenAbi = [
 'function balanceOf(address) view returns (uint256)',
 'function allowance(address,address) view returns (uint256)',
 'function approve(address,uint256) returns (bool)'
];
const originAbi = [
 'function approveCommitment(bytes32,address,uint64,bytes32,address,uint256) returns (bytes32)',
 'function authorizeMilestone(bytes32,address,uint64,uint256,address,bytes32,uint256,address,uint256) returns (bytes32,bytes32)'
];
const el = id => document.getElementById(id);
const same = (a,b) => a.toLowerCase() === b.toLowerCase();
const ref = value => /^0x[0-9a-fA-F]{64}$/.test(value) && BigInt(value) !== 0n;
const amount = value => {
 if (!/^(?:0|[1-9]\d*)(?:\.\d{1,6})?$/.test(value)) throw Error('Enter a USDC amount with at most six decimals');
 const units = parseUnits(value,6);
 if (units <= 0n) throw Error('Amount must be positive');
 return units;
};
function output(id,message,href){
 const target=el(id);target.replaceChildren(document.createTextNode(message));
 if(href){const link=document.createElement('a');link.href=href;link.target='_blank';link.rel='noopener noreferrer';link.textContent=' View transaction ↗';target.append(link)}
}
async function connectedWallet(){
 if(!window.ethereum)throw Error('Connect a browser wallet first');
 const provider=new BrowserProvider(window.ethereum);
 const network=await provider.getNetwork();
 if(network.chainId!==CHAIN)throw Error('Switch your wallet to Base Sepolia');
 const accounts=await provider.send('eth_accounts',[]);
 if(accounts.length===0)throw Error('Connect your wallet in the header first');
 const signer=await provider.getSigner();
 const account=await signer.getAddress();
 if(!same(accounts[0],account))throw Error('Wallet account changed during preparation');
 return {provider,signer,account};
}
async function context(orgId,treasuryAddress,requireOrigin=true){
 const {provider,signer,account}=await connectedWallet();
 if(!ref(orgId))throw Error('Select a valid organization ID');
 const registry=new Contract(REGISTRY,registryAbi,signer);
 const treasury=new Contract(treasuryAddress,treasuryAbi,signer);
 const token=new Contract(USDC,tokenAbi,signer);
 const origin=new Contract(ORIGIN,originAbi,signer);
 const [org,epoch,linkedRegistry,linkedToken,authorized]=await Promise.all([
  registry.getOrganization(orgId),registry.orgEpoch(orgId),treasury.registry(),treasury.usdc(),registry.isAuthorizedOrigin(orgId,CHAIN,ORIGIN)
 ]);
 if(!same(org.orgId,orgId)||!org.active)throw Error('Organization is unavailable or inactive');
 if(!same(linkedRegistry,REGISTRY)||!same(linkedToken,USDC)||(requireOrigin&&!authorized))throw Error('Contract authority or token link mismatch');
 if(epoch===0n)throw Error('Organization epoch is unavailable');
 return {provider,signer,account,registry,treasury,token,origin,org,epoch};
}
async function run(buttonId,statusId,operation){
 const button=el(buttonId);if(button.disabled)return;
 button.disabled=true;output(statusId,'Checking current wallet and chain state…');
 try{await operation(message=>output(statusId,message))}
 catch(error){output(statusId,'Stopped: '+(error?.shortMessage||error?.message||String(error)))}
 finally{button.disabled=false}
}
async function submit(call,args,statusId,refresh,expectedAccount){
 const estimate=await call.estimateGas(...args);
 if(estimate<=0n)throw Error('Transaction gas estimate unavailable');
 const chain=BigInt(await window.ethereum.request({method:'eth_chainId'}));
 const accounts=await window.ethereum.request({method:'eth_accounts'});
 if(chain!==CHAIN||!accounts.length||!same(accounts[0],expectedAccount))throw Error('Wallet account or network changed before signing');
 output(statusId,'Wallet confirmation required. Estimated gas: '+estimate.toString()+'.');
 const tx=await call(...args);
 output(statusId,'Submitted '+tx.hash+'. Waiting for Base Sepolia receipt…','https://sepolia.basescan.org/tx/'+tx.hash);
 const receipt=await tx.wait(1);
 if(receipt?.status!==1)throw Error('Transaction reverted: '+tx.hash);
 output(statusId,'Source transaction confirmed at block '+receipt.blockNumber+'. Reactive delivery and payment require separate on-chain checks.','https://sepolia.basescan.org/tx/'+tx.hash);
 await refresh();
 return receipt;
}
export function setupActions({currentOrg,currentTreasury,refresh,onCreated}){
 const prepare=()=>context(currentOrg(),currentTreasury());
 el('create-organization').addEventListener('click',()=>run('create-organization','organization-result',async()=>{
  const {signer,account}=await connectedWallet(),name=el('new-org-name').value.trim();
  if(name.length<2||name.length>100)throw Error('Enter an organization name of 2 to 100 characters');
  const registry=new Contract(REGISTRY,registryAbi,signer);
  const receipt=await submit(registry.createOrganization,[name,account],'organization-result',async()=>{},account);
  const event=receipt.logs.map(log=>{try{return registry.interface.parseLog(log)}catch{return null}}).find(log=>log?.name==='OrganizationCreated');
  if(!event||!same(event.args.admin,account))throw Error('Creation receipt lacked the expected organization event; inspect the transaction');
  const id=event.args.orgId;
  onCreated(id);
  output('organization-result','Created organization '+id+'. Configure its Base governance origin and roles before approving commitments.','https://sepolia.basescan.org/tx/'+receipt.hash);
 }));
 el('configure-origin').addEventListener('click',()=>run('configure-origin','organization-result',async()=>{
  const c=await context(currentOrg(),currentTreasury(),false),orgId=currentOrg();
  if(!same(c.org.admin,c.account)||!await c.registry.checkRole(orgId,c.account,1))throw Error('Only the organization admin can configure its origin');
  const existing=await c.registry.getOriginConfig(orgId,CHAIN);
  if(existing.emitter!=='0x0000000000000000000000000000000000000000'&&!same(existing.emitter,ORIGIN))throw Error('Another Base origin is configured; review it before changing authority');
  await submit(c.registry.configureOrigin,[orgId,CHAIN,ORIGIN,true],'organization-result',refresh,c.account);
 }));
 el('grant-organization-role').addEventListener('click',()=>run('grant-organization-role','organization-result',async()=>{
  const c=await context(currentOrg(),currentTreasury(),false),orgId=currentOrg(),recipient=el('role-recipient').value.trim(),role=Number(el('role-kind').value);
  if(!same(c.org.admin,c.account)||!await c.registry.checkRole(orgId,c.account,1))throw Error('Only the organization admin can grant roles');
  if(!isAddress(recipient)||![3,4].includes(role))throw Error('Choose an executor or verifier and a valid wallet address');
  if(await c.registry.checkRole(orgId,recipient,role))throw Error('This role is already granted');
  await submit(c.registry.grantRole,[orgId,recipient,role],'organization-result',refresh,c.account);
 }));
 el('new-proposal').addEventListener('click',()=>{
  const bytes=new Uint8Array(32);crypto.getRandomValues(bytes);
  el('proposal-ref').value='0x'+Array.from(bytes,b=>b.toString(16).padStart(2,'0')).join('');
  output('approval-result','New proposal reference generated locally. Keep it to inspect and authorize this commitment later.');
 });
 el('usdc-approve').addEventListener('click',()=>run('usdc-approve','funding-result',async()=>{
  const c=await context(currentOrg(),currentTreasury(),false),units=amount(el('deposit-amount').value.trim());
  if(await c.token.balanceOf(c.account)<units)throw Error('Wallet USDC balance is too low');
  const existing=await c.token.allowance(c.account,await c.treasury.getAddress());
  if(existing!==0n)throw Error('An allowance already exists ('+existing+'). Inspect it before changing approval');
  await submit(c.token.approve,[await c.treasury.getAddress(),units],'funding-result',refresh,c.account);
 }));
 el('usdc-deposit').addEventListener('click',()=>run('usdc-deposit','funding-result',async()=>{
  const c=await context(currentOrg(),currentTreasury(),false),units=amount(el('deposit-amount').value.trim());
  if(await c.token.balanceOf(c.account)<units)throw Error('Wallet USDC balance is too low');
  if(await c.token.allowance(c.account,await c.treasury.getAddress())<units)throw Error('Approve this USDC amount before depositing');
  await submit(c.treasury.deposit,[currentOrg(),units],'funding-result',refresh,c.account);
 }));
 el('commitment-approve').addEventListener('click',()=>run('commitment-approve','approval-result',async()=>{
  const c=await prepare(),orgId=currentOrg(),proposal=el('proposal-ref').value.trim(),recipient=el('recipient-address').value.trim(),units=amount(el('approval-amount').value.trim());
  if(!ref(proposal))throw Error('Generate or enter a nonzero 32-byte proposal reference');
  if(!isAddress(recipient))throw Error('Enter a valid recipient address');
  if(!await c.registry.checkRole(orgId,c.account,3))throw Error('Wallet lacks governance executor permission');
  const accounting=await c.treasury.getOrgAccounting(orgId);
  if(accounting.available<units&&!window.confirm('Available treasury funds are below this amount. Governance may approve an unfunded commitment, but no USDC will be reserved or paid unless funds become available and Reactive processes it. Continue to your wallet?')){
   output('approval-result','Approval cancelled. No transaction requested.');return;
  }
  const id=await c.treasury.computeCommitmentId(CHAIN,ORIGIN,orgId,proposal);
  const existing=await c.treasury.getCommitment(orgId,id);
  if(existing[0]!=='0x0000000000000000000000000000000000000000')throw Error('This commitment already exists; inspect it before another approval');
  const receipt=await submit(c.origin.approveCommitment,[orgId,c.org.admin,c.epoch,proposal,recipient,units],'approval-result',refresh,c.account);
  el('lookup-proposal').value=proposal;
  output('approval-result','Governance source confirmed. Commitment '+id+' is ready to inspect in Commitment details. Its funded or unfunded state depends on the separate Reactive callback; check that state before authorizing a milestone.','https://sepolia.basescan.org/tx/'+receipt.hash);
 }));
 el('commitment-lookup').addEventListener('click',()=>run('commitment-lookup','commitment-result',async()=>{
  const c=await prepare(),proposal=el('lookup-proposal').value.trim();
  if(!ref(proposal))throw Error('Enter a nonzero 32-byte proposal reference');
  const id=await c.treasury.computeCommitmentId(CHAIN,ORIGIN,currentOrg(),proposal);
  const result=await c.treasury.getCommitment(currentOrg(),id);
  output('commitment-result','Commitment '+id+' · recipient '+result[0]+' · original '+result[1]+' · paid '+result[2]+' · outstanding '+result[3]+' · released '+result[4]+' · status '+result[5]+' · funded '+result[6]+'. All token values are USDC base units.');
 }));
 el('milestone-authorize').addEventListener('click',()=>run('milestone-authorize','milestone-result',async()=>{
  const c=await prepare(),orgId=currentOrg(),proposal=el('lookup-proposal').value.trim(),beneficiary=el('milestone-beneficiary').value.trim(),units=amount(el('milestone-amount').value.trim());
  const sequenceText=el('milestone-sequence').value.trim();
  if(!ref(proposal)||!isAddress(beneficiary)||!/^\d+$/.test(sequenceText)||BigInt(sequenceText)===0n)throw Error('Enter a valid proposal, beneficiary and positive sequence');
  if(!await c.registry.checkRole(orgId,c.account,4))throw Error('Wallet lacks milestone verifier permission');
  const id=await c.treasury.computeCommitmentId(CHAIN,ORIGIN,orgId,proposal);
  const commitment=await c.treasury.getCommitment(orgId,id);
  if(!commitment[6]||commitment[3]<units)throw Error('Commitment is not funded for this milestone amount');
  await submit(c.origin.authorizeMilestone,[orgId,c.org.admin,c.epoch,CHAIN,ORIGIN,proposal,BigInt(sequenceText),beneficiary,units],'milestone-result',refresh,c.account);
 }));
}
