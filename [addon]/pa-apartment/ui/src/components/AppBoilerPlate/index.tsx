type BoilerPlateProps = {
  children: React.ReactNode;
};
const BoilerPlate: React.FC<BoilerPlateProps> = ({ children }) => {
  return (
    <div className="w-full h-full flex">
      <div className="w-full h-full flex flex-col">
        <div
          className={
            "rounded-3xl w-full h-full grid grid-cols-12 bg-gradient-to-tl from-[rgb(18_19_20)] to-[rgb(36_68_90)]"
          }
        >
          <div className="h-full w-full col-span-3">
            <div
              className={"rounded-3xl w-full h-full bg-cover bg-center"}
              style={{
                backgroundImage: "url(images/apartment_elegant.png)",
              }}
            ></div>
          </div>
          <div className="w-full h-full overflow-auto scrollbar-hide col-span-9">
            {children}
          </div>
        </div>
      </div>
    </div>
  );
};

export default BoilerPlate;
