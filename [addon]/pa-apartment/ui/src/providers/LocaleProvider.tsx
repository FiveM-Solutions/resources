import { createContext, useState } from "react";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { LocaleContextProps, LocaleProps } from "../types/LocaleProviderTypes";
import { debugData } from "../utils/debugData";

debugData([
  {
    action: "ui:setLocale",
    data: {
      text_job_pad: "JobPad",
      text_app_apartment: "Apartment App",
      text_search: "Search",
      text_file: "File",
      text_order: "Order",
      text_image: "Image",
      text_history: "History",
      text_place_marks: "Place Marks",
      text_screen: "Screen",
      text_help: "Help",
      text_apartment_system: "Apartment System",
      text_label: "Label",
      text_market_price: "Price",
      text_money_type: "$",
      text_attention: "Attention",
      desc_before_buying:
        "Before buying check documents of seller and about room!",
      text_purchase_property: "Purchase Property",
      desc_purchase_propery: "Purchase Property",
      text_floors: "Floors",
      text_name: "Name, Surname",
      text_room: "Room",
      text_signature: "Signature",
      text_rent_daily: "Rent Daily",
      no_rent: "Since you did not choose a rental day, you are purchasing it.",
      text_price: "Price",
      text_confirm_purchase: "Confirm",
      text_apartment_about: "Manage Your Home",
      text_owner: "Owner",
      text_rental_date: "Rental Date",
      text_time: "Time",
      text_life_time: "Life Time",
      text_wall_color: "Wall Color",
      desc_wall_color: "Color your walls.",
      text_modify: "Modify",
      desc_modify: "Modify your room.",
      text_security_system: "Security System",
      desc_security_system: "System active.",
      text_option_lights: "Lights",
      desc_option_lights: "Toggle room lights.",
      text_permissions: "Permissions",
      desc_permissions: "Change a users permissions.",
      text_guest: "Guest",
      text_add: "Add",
      text_player_id: "Player ID",
      text_exit_room: "Exit The Room",
      desc_exit_room: "You won't have this room anymore.",
      text_floor: "Room Floor",
      text_door_number: "Door Number",
      text_save: "Save",
      text_furniture_list: "Furniture List",
      desc_furniture_list: "Objects you can place or own.",
      text_purchase: "Purchase",
      text_owned: "Owned",
      text_back_to_owned: "Back To Owned",
      put_in_storage: "Put in storage",
      text_resell: "Re-sell",
      text_place_on_ground: "Place on ground",
      edit_furniture: "Edit furniture",
      object_settings: "Object Settings",
      desc_object_settings: "Fine tune your placed object.",
      text_movement: "Movement",
      text_speed: "Speed",
      text_rotation: "Rotation",
      text_object_size: "Object Size",
      text_size: "Size",
      text_delete: "Delete",
      text_slow: "Slow",
      text_fast: "Fast",
      text_mouse: "Mouse",
      text_pos_rot_reset: "Pos/Rot Reset",
      text_pos_rot_move: "Pos/Rot Move",
      text_pos_z: "Pos Z",
      text_rot_y: "Rot Y",
      text_movement_type: "Movement Type",
      text_cctv: "Cameras",
      desc_cctv: "Open cameras.",
      text_select_floor: "Select Floor",
      text_manage_home: "Manage Your Room",
      desc_manage_home: "Real estate security and settings.",
      text_apartment: "Aparment",
      text_furniture: "Furniture",
      text_exit: "Exit",
      text_hide_panel: "Hide Panel",
      text_show_panel: "Show Panel",
    },
  },
]);

export const LocaleCtx = createContext<LocaleContextProps>(
  {} as LocaleContextProps
);

export const LocaleProvider: React.FC<{ children: React.ReactNode }> = ({
  children,
}) => {
  const [locale, setLocale] = useState<LocaleProps>({} as LocaleProps);

  useNuiEvent("ui:setLocale", async (data: LocaleProps) => setLocale(data));

  const value = {
    locale,
    setLocale,
  };

  return <LocaleCtx.Provider value={value}>{children}</LocaleCtx.Provider>;
};

export default LocaleProvider;
