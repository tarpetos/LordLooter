using System;
using System.Collections.Generic;
using System.Linq;
using TaleWorlds.CampaignSystem;
using TaleWorlds.CampaignSystem.Actions;
using TaleWorlds.CampaignSystem.Party;
using TaleWorlds.Core;
using TaleWorlds.Library;
using TaleWorlds.ObjectSystem;
using TaleWorlds.Localization;
using LordCaptor;

namespace LordLooter
{
    public class LordLooterBehavior : CampaignBehaviorBase
    {
        public override void RegisterEvents()
        {
            LordCaptorManager.OnAddCustomActions -= OnAddCustomActions;
            LordCaptorManager.OnAddCustomActions += OnAddCustomActions;
            
            LordCaptorManager.OnCustomActionSelected -= OnCustomActionSelected;
            LordCaptorManager.OnCustomActionSelected += OnCustomActionSelected;
        }

        public override void SyncData(IDataStore dataStore)
        {
        }

        private static void OnAddCustomActions(List<InquiryElement> options, bool isApplyToAll)
        {
            if (isApplyToAll)
            {
                options.Add(new InquiryElement("execute_loot_all", new TextObject("{=lord_looter_btn_execute_all}Execute All & Loot").ToString(), null, true, ""));
            }
            else
            {
                options.Add(new InquiryElement("execute_loot", new TextObject("{=lord_looter_btn_execute}Execute & Loot Selected").ToString(), null, true, ""));
            }
        }

        private static bool OnCustomActionSelected(string choice, List<Hero> targetHeroes, bool fromShiftO)
        {
            if (choice == "execute_loot" || choice == "execute_loot_all")
            {
                foreach (Hero h in targetHeroes)
                {
                    if (fromShiftO)
                    {
                        if (PartyBase.MainParty != null && PartyBase.MainParty.PrisonRoster != null)
                            PartyBase.MainParty.PrisonRoster.RemoveTroop(h.CharacterObject, 1);
                    }
                    else
                    {
                        TakePrisonerAction.Apply(PartyBase.MainParty, h);
                    }
                    
                    LootExecutedLord(h);
                    KillCharacterAction.ApplyByExecution(h, Hero.MainHero, true, true);
                    ApplyPenalties(h);
                }
                return true;
            }
            return false;
        }

        private static void LootExecutedLord(Hero victim)
        {
            if (victim == null || victim.BattleEquipment == null) return;

            bool playerLootedSomething = false;

            for (EquipmentIndex i = EquipmentIndex.WeaponItemBeginSlot; i < EquipmentIndex.NumEquipmentSetSlots; i++)
            {
                EquipmentElement eqElement = victim.BattleEquipment[i];
                if (eqElement.Item != null && !eqElement.IsEmpty)
                {
                    ItemObject item = eqElement.Item;
                    ItemModifier finalModifier = null;

                    float rng = MBRandom.RandomFloat;
                    if (rng <= 0.90f)
                    {
                        finalModifier = GetNegativeModifier(item);
                    }
                    else
                    {
                        finalModifier = eqElement.ItemModifier;
                    }

                    EquipmentElement lootedItem = new EquipmentElement(item, finalModifier);
                    MobileParty.MainParty.ItemRoster.AddToCounts(lootedItem, 1);
                    playerLootedSomething = true;
                    
                    victim.BattleEquipment[i] = new EquipmentElement();
                }
            }

            if (playerLootedSomething)
            {
                TextObject textObject = new TextObject("{=lordlooter_looted}You looted {VICTIM_NAME}'s equipment.");
                textObject.SetTextVariable("VICTIM_NAME", victim.Name);
                InformationManager.DisplayMessage(new InformationMessage(textObject.ToString(), Colors.Green));
            }
        }

        private static ItemModifier GetNegativeModifier(ItemObject item)
        {
            if (item != null && item.ItemComponent != null && item.ItemComponent.ItemModifierGroup != null)
            {
                ItemModifier worst = null;
                foreach (ItemModifier mod in item.ItemComponent.ItemModifierGroup.ItemModifiers)
                {
                    if (mod.PriceMultiplier < 1f)
                    {
                        if (worst == null || mod.PriceMultiplier < worst.PriceMultiplier)
                        {
                            worst = mod;
                        }
                    }
                }
                return worst;
            }
            return null;
        }

        private static void ApplyPenalties(Hero victim)
        {
            if (MobileParty.MainParty != null)
            {
                MobileParty.MainParty.RecentEventsMorale -= 15f;
                TextObject moraleText = new TextObject("{=lordlooter_morale_loss}Your party is disgusted by the desecration of a noble's corpse. Morale decreased.");
                InformationManager.DisplayMessage(new InformationMessage(moraleText.ToString(), Colors.Red));
            }

            if (Clan.PlayerClan != null && victim.Clan != null)
            {
                int clanTier = MathF.Max(0, victim.Clan.Tier);
                float influenceLoss = 20f + (clanTier * 15f);

                if (victim.IsFactionLeader)
                {
                    influenceLoss += 75f;
                }

                ChangeClanInfluenceAction.Apply(Clan.PlayerClan, -influenceLoss);
                TextObject influenceText = new TextObject("{=lordlooter_influence_loss}Lost {INFLUENCE_AMOUNT} influence for looting a noble.");
                influenceText.SetTextVariable("INFLUENCE_AMOUNT", MathF.Round(influenceLoss));
                InformationManager.DisplayMessage(new InformationMessage(influenceText.ToString(), Colors.Red));
            }
        }
    }
}
